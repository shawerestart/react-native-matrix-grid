package com.matrixgrid

import android.content.Context
import android.graphics.Typeface
import android.util.TypedValue
import android.view.Gravity
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView

internal class MatrixGridHeaderView(context: Context) : HorizontalScrollView(context) {
  private val rowLayout = LinearLayout(context).apply {
    orientation = LinearLayout.HORIZONTAL
  }

  private val headerCells = mutableListOf<TextView>()
  private var scrollableColumns: List<ColumnDef> = emptyList()
  private var onHeaderClick: ((columnId: String) -> Unit)? = null
  private var sortColumnId: String? = null
  private var sortDirection: String = "asc"

  init {
    isHorizontalScrollBarEnabled = false
    isFillViewport = true
    overScrollMode = OVER_SCROLL_NEVER
    isEnabled = false
    addView(
      rowLayout,
      LayoutParams(LayoutParams.WRAP_CONTENT, LayoutParams.MATCH_PARENT)
    )
  }

  fun setOnHeaderClick(listener: ((columnId: String) -> Unit)?) {
    onHeaderClick = listener
  }

  fun setSortState(columnId: String?, direction: String) {
    sortColumnId = columnId
    sortDirection = direction
    updateHeaderTitles()
  }

  fun configure(columns: List<ColumnDef>, theme: MatrixGridTheme, headerHeight: Int) {
    scrollableColumns = columns.drop(1)
    setBackgroundColor(theme.headerBackgroundColor)

    if (headerCells.size != scrollableColumns.size) {
      rowLayout.removeAllViews()
      headerCells.clear()
      scrollableColumns.forEach { column ->
        val label =
          TextView(context).apply {
            includeFontPadding = false
            maxLines = 1
            isSingleLine = true
            gravity = Gravity.CENTER
            setTypeface(typeface, Typeface.BOLD)
            isClickable = true
            isFocusable = true
            setOnClickListener { onHeaderClick?.invoke(column.id) }
          }
        headerCells.add(label)
        rowLayout.addView(
          label,
          LinearLayout.LayoutParams(column.width, headerHeight)
        )
      }
    }

    headerCells.forEachIndexed { index, label ->
      val column = scrollableColumns[index]
      label.setTextColor(theme.headerTextColor)
      label.setTextSize(TypedValue.COMPLEX_UNIT_PX, theme.fontSizePx)
      label.layoutParams.width = column.width
    }

    updateHeaderTitles()
  }

  private fun updateHeaderTitles() {
    scrollableColumns.forEachIndexed { index, column ->
      val label = headerCells[index]
      val indicator =
        if (column.id == sortColumnId) {
          if (sortDirection == "asc") " ▲" else " ▼"
        } else {
          ""
        }
      label.text = column.title + indicator
    }
  }

  fun applyHorizontalScroll(scrollX: Int) {
    rowLayout.translationX = -scrollX.toFloat()
  }
}
