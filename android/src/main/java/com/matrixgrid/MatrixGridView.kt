package com.matrixgrid

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Typeface
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.ViewConfiguration
import android.widget.FrameLayout
import android.widget.TextView
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.facebook.react.bridge.ReactContext
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.ReadableMap
import com.facebook.react.uimanager.UIManagerHelper
import com.facebook.react.uimanager.events.Event
import com.facebook.react.uimanager.events.EventDispatcher
import org.json.JSONArray
import kotlin.math.abs

@SuppressLint("ViewConstructor")
class MatrixGridView(context: Context) : FrameLayout(context) {
  private val reactContext: ReactContext = context as ReactContext
  private val mainHandler = Handler(Looper.getMainLooper())

  private val cornerView =
    TextView(context).apply {
      includeFontPadding = false
      maxLines = 1
      isSingleLine = true
      gravity = Gravity.CENTER
      setTypeface(typeface, Typeface.BOLD)
      isClickable = true
      isFocusable = true
    }

  private val headerView = MatrixGridHeaderView(context)
  private val fixedColumnRecyclerView = RecyclerView(context)
  private val bodyRecyclerView = RecyclerView(context)
  private val bodyLayoutManager =
    LinearLayoutManager(context, RecyclerView.VERTICAL, false)

  private val scrollCoordinator = MatrixGridScrollCoordinator()
  private val dataSource = MatrixGridDataSource()
  private val bodyAdapter = MatrixGridBodyAdapter(::emitCellPress, ::emitCellLongPress)
  private val fixedAdapter = MatrixGridFixedAdapter(::emitCellPress, ::emitCellLongPress)

  private var columns: List<ColumnDef> = emptyList()
  private var theme: MatrixGridTheme = MatrixGridDataParser.parseTheme(null, context)
  private var rowHeightPx: Int = dp(44)
  private var headerHeightPx: Int = dp(32)

  private var frozenWidthPx: Int = 0
  private var bodyViewportWidthPx: Int = 0

  private val touchSlop = ViewConfiguration.get(context).scaledTouchSlop
  private var horizontalDragActive = false
  private var horizontalDragStartX = 0f
  private var horizontalDragStartY = 0f
  private var horizontalDragLastX = 0f

  private val pendingPatches = ArrayList<RowPatch>()
  private var patchFlushScheduled = false
  private var visibleRangeDispatchScheduled = false
  private var onSortListener: (() -> Unit)? = null
  private var onVisibleRangeListener: (() -> Unit)? = null

  init {
    clipChildren = true
    clipToPadding = true

    cornerView.setOnClickListener {
      columns.firstOrNull()?.let { handleHeaderClick(it.id) }
    }

    headerView.setOnHeaderClick { columnId -> handleHeaderClick(columnId) }

    fixedColumnRecyclerView.apply {
      layoutManager = LinearLayoutManager(context, RecyclerView.VERTICAL, false)
      adapter = fixedAdapter
      isNestedScrollingEnabled = false
      overScrollMode = OVER_SCROLL_NEVER
      setHasFixedSize(true)
      itemAnimator = null
    }

    bodyRecyclerView.apply {
      layoutManager = bodyLayoutManager
      adapter = bodyAdapter
      overScrollMode = OVER_SCROLL_NEVER
      setHasFixedSize(true)
      itemAnimator = null
    }

    bodyRecyclerView.addOnScrollListener(
      object : RecyclerView.OnScrollListener() {
        override fun onScrolled(recyclerView: RecyclerView, dx: Int, dy: Int) {
          syncVerticalScrollFromBody()
          scheduleVisibleRangeDispatch()
        }
      }
    )

    bodyRecyclerView.addOnItemTouchListener(
      object : RecyclerView.SimpleOnItemTouchListener() {
        override fun onInterceptTouchEvent(
          recyclerView: RecyclerView,
          event: MotionEvent,
        ): Boolean {
          when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
              horizontalDragActive = false
              horizontalDragStartX = event.x
              horizontalDragStartY = event.y
              horizontalDragLastX = event.x
            }

            MotionEvent.ACTION_MOVE -> {
              val totalDeltaX = event.x - horizontalDragStartX
              val totalDeltaY = event.y - horizontalDragStartY
              if (
                !horizontalDragActive &&
                abs(totalDeltaX) > touchSlop &&
                abs(totalDeltaX) > abs(totalDeltaY)
              ) {
                horizontalDragActive = true
                recyclerView.parent?.requestDisallowInterceptTouchEvent(true)
                return true
              }
            }
          }
          return horizontalDragActive
        }

        override fun onTouchEvent(recyclerView: RecyclerView, event: MotionEvent) {
          if (!horizontalDragActive) {
            return
          }

          when (event.actionMasked) {
            MotionEvent.ACTION_MOVE -> {
              val deltaX = event.x - horizontalDragLastX
              scrollCoordinator.scrollBy(deltaX.toInt())
              horizontalDragLastX = event.x
            }

            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
              horizontalDragActive = false
            }
          }
        }
      }
    )

    scrollCoordinator.addListener {
      headerView.applyHorizontalScroll(scrollCoordinator.scrollX)
      bodyAdapter.setScrollX(scrollCoordinator.scrollX)
    }

    addView(cornerView)
    addView(headerView)
    addView(fixedColumnRecyclerView)
    addView(bodyRecyclerView)
  }

  fun setColumns(columnsArray: ReadableArray?) {
    columns = MatrixGridDataParser.parseColumns(columnsArray)
    applyData()
  }

  fun setRowsJson(rowsJson: String?) {
    dataSource.setRows(MatrixGridDataParser.parseRowsJson(rowsJson))
    applyData()
  }

  fun setRowHeight(rowHeight: Float) {
    rowHeightPx = rowHeight.toInt().coerceAtLeast(1)
    applyData()
  }

  fun setHeaderHeight(headerHeight: Float) {
    headerHeightPx = headerHeight.toInt().coerceAtLeast(1)
    requestLayout()
    applyData()
  }

  fun setTheme(themeMap: ReadableMap?) {
    theme = MatrixGridDataParser.parseTheme(themeMap, context)
    setBackgroundColor(theme.backgroundColor)
    applyData()
  }

  fun patchRows(patchesJson: String?) {
    val patches = MatrixGridDataParser.parsePatchesJson(patchesJson)
    if (patches.isEmpty()) {
      return
    }
    pendingPatches.addAll(patches)
    schedulePatchFlush()
  }

  fun scrollToRow(rowId: String?, animated: Boolean) {
    if (rowId.isNullOrEmpty()) {
      return
    }
    val index = dataSource.indexOf(rowId)
    if (index < 0) {
      return
    }
    if (animated) {
      bodyRecyclerView.smoothScrollToPosition(index)
    } else {
      bodyLayoutManager.scrollToPositionWithOffset(index, 0)
      syncVerticalScrollFromBody()
    }
  }

  fun setSort(columnId: String?, direction: String?) {
    if (columnId.isNullOrEmpty() || direction.isNullOrEmpty() || columns.isEmpty()) {
      return
    }
    applySort(columnId, direction, emitEvent = false)
  }

  private fun schedulePatchFlush() {
    if (patchFlushScheduled) {
      return
    }
    patchFlushScheduled = true
    mainHandler.postDelayed(
      {
        patchFlushScheduled = false
        flushPatches()
      },
      PATCH_FRAME_MS,
    )
  }

  private fun flushPatches() {
    if (pendingPatches.isEmpty()) {
      return
    }
    val patches = pendingPatches.toList()
    pendingPatches.clear()
    val changedIndices = dataSource.patch(patches, columns)
    if (changedIndices.isEmpty()) {
      return
    }
    bodyAdapter.notifyPatches(changedIndices)
    fixedAdapter.notifyPatches(changedIndices)
    updateHeaderSortState()
  }

  private fun handleHeaderClick(columnId: String) {
    val column = columns.find { it.id == columnId } ?: return
    if (!column.sortable) {
      return
    }

    val nextDirection =
      if (dataSource.sortColumnId == columnId && dataSource.sortDirection == "asc") {
        "desc"
      } else {
        "asc"
      }
    applySort(columnId, nextDirection, emitEvent = true)
  }

  private fun applySort(columnId: String, direction: String, emitEvent: Boolean) {
    dataSource.sort(columnId, direction, columns)
    bodyAdapter.submit(dataSource, columns, theme, rowHeightPx)
    fixedAdapter.submit(dataSource, columns.firstOrNull(), theme, rowHeightPx)
    updateHeaderSortState()

    if (emitEvent) {
      emitSort(columnId, direction)
    }
  }

  private fun updateHeaderSortState() {
    headerView.setSortState(dataSource.sortColumnId, dataSource.sortDirection)
    val frozenColumn = columns.firstOrNull()
    if (frozenColumn != null && frozenColumn.id == dataSource.sortColumnId) {
      val indicator =
        if (dataSource.sortDirection == "asc") {
          " ▲"
        } else {
          " ▼"
        }
      cornerView.text = frozenColumn.title + indicator
    } else {
      cornerView.text = columns.firstOrNull()?.title ?: ""
    }
  }

  private fun scheduleVisibleRangeDispatch() {
    if (onVisibleRangeListener == null || visibleRangeDispatchScheduled) {
      return
    }
    visibleRangeDispatchScheduled = true
    mainHandler.postDelayed(
      {
        visibleRangeDispatchScheduled = false
        dispatchVisibleRangeIfNeeded()
      },
      VISIBLE_RANGE_DEBOUNCE_MS,
    )
  }

  private fun dispatchVisibleRangeIfNeeded() {
    if (onVisibleRangeListener == null) {
      return
    }
    val first = bodyLayoutManager.findFirstVisibleItemPosition()
    val last = bodyLayoutManager.findLastVisibleItemPosition()
    if (first == RecyclerView.NO_POSITION || last == RecyclerView.NO_POSITION) {
      return
    }

    val rowIds = JSONArray()
    for (index in first..last) {
      dataSource.rowIdAt(index)?.let { rowIds.put(it) }
    }

    val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
    dispatchGridEvent(
      VisibleRangeEvent(surfaceId, id, first, last, rowIds.toString())
    )
  }

  private fun applyData() {
    if (columns.isEmpty()) {
      return
    }

    val frozenColumn = columns.firstOrNull()
    frozenWidthPx = frozenColumn?.width ?: 0

    cornerView.text = frozenColumn?.title ?: ""
    cornerView.setBackgroundColor(theme.headerBackgroundColor)
    cornerView.setTextColor(theme.headerTextColor)
    cornerView.setTextSize(TypedValue.COMPLEX_UNIT_PX, theme.fontSizePx)

    headerView.configure(columns, theme, headerHeightPx)
    bodyAdapter.submit(dataSource, columns, theme, rowHeightPx)
    fixedAdapter.submit(dataSource, frozenColumn, theme, rowHeightPx)
    updateHeaderSortState()

    updateHorizontalBounds()
    requestLayout()
    post { scheduleVisibleRangeDispatch() }
  }

  override fun onLayout(changed: Boolean, left: Int, top: Int, right: Int, bottom: Int) {
    super.onLayout(changed, left, top, right, bottom)

    val width = right - left
    val height = bottom - top
    if (width <= 0 || height <= 0) {
      return
    }

    bodyViewportWidthPx = width - frozenWidthPx

    cornerView.layout(0, 0, frozenWidthPx, headerHeightPx)
    headerView.layout(frozenWidthPx, 0, width, headerHeightPx)
    fixedColumnRecyclerView.layout(0, headerHeightPx, frozenWidthPx, height)
    bodyRecyclerView.layout(frozenWidthPx, headerHeightPx, width, height)

    updateHorizontalBounds()
  }

  private fun updateHorizontalBounds() {
    val scrollableWidth = bodyAdapter.scrollableContentWidth(columns)
    val maxScrollX = (scrollableWidth - bodyViewportWidthPx).coerceAtLeast(0)
    scrollCoordinator.setMaxScrollX(maxScrollX)
    headerView.applyHorizontalScroll(scrollCoordinator.scrollX)
    bodyAdapter.setScrollX(scrollCoordinator.scrollX)
  }

  private fun syncVerticalScrollFromBody() {
    val offset = bodyRecyclerView.computeVerticalScrollOffset()
    fixedColumnRecyclerView.scrollTo(0, offset)
  }

  fun setOnSortListener(listener: (() -> Unit)?) {
    onSortListener = listener
  }

  fun setOnVisibleRangeChangeListener(listener: (() -> Unit)?) {
    onVisibleRangeListener = listener
    if (listener != null) {
      scheduleVisibleRangeDispatch()
    }
  }

  private fun emitCellPress(rowId: String, columnId: String) {
    val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
    dispatchGridEvent(CellPressEvent(surfaceId, id, rowId, columnId))
  }

  private fun emitCellLongPress(rowId: String, columnId: String) {
    val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
    dispatchGridEvent(CellLongPressEvent(surfaceId, id, rowId, columnId))
  }

  private fun emitSort(columnId: String, direction: String) {
    val surfaceId = UIManagerHelper.getSurfaceId(reactContext)
    dispatchGridEvent(SortEvent(surfaceId, id, columnId, direction))
    onSortListener?.invoke()
  }

  private fun dispatchGridEvent(event: Event<*>) {
    val dispatcher: EventDispatcher? =
      UIManagerHelper.getEventDispatcherForReactTag(reactContext, id)
    dispatcher?.dispatchEvent(event)
  }

  private fun dp(value: Int): Int {
    return TypedValue.applyDimension(
      TypedValue.COMPLEX_UNIT_DIP,
      value.toFloat(),
      resources.displayMetrics,
    ).toInt()
  }

  companion object {
    private const val PATCH_FRAME_MS = 16L
    private const val VISIBLE_RANGE_DEBOUNCE_MS = 100L
  }
}
