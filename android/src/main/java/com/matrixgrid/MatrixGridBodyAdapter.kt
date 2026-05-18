package com.matrixgrid

import android.view.ViewGroup
import androidx.recyclerview.widget.RecyclerView

internal class MatrixGridBodyAdapter(
  private val onCellPress: (rowId: String, columnId: String) -> Unit,
  private val onCellLongPress: (rowId: String, columnId: String) -> Unit,
) : RecyclerView.Adapter<MatrixGridBodyAdapter.RowHolder>() {
  private var dataSource: MatrixGridDataSource? = null
  private var columns: List<ColumnDef> = emptyList()
  private var theme: MatrixGridTheme = defaultTheme()
  private var rowHeight: Int = 0
  private var scrollX: Int = 0

  fun submit(
    dataSource: MatrixGridDataSource,
    columns: List<ColumnDef>,
    theme: MatrixGridTheme,
    rowHeight: Int,
  ) {
    this.dataSource = dataSource
    this.columns = columns
    this.theme = theme
    this.rowHeight = rowHeight
    notifyDataSetChanged()
  }

  fun setScrollX(scrollX: Int) {
    if (this.scrollX == scrollX) {
      return
    }
    this.scrollX = scrollX
    notifyItemRangeChanged(0, itemCount, PAYLOAD_SCROLL_X)
  }

  fun notifyPatches(indices: Set<Int>) {
    indices.forEach { index ->
      if (index in 0 until itemCount) {
        notifyItemChanged(index)
      }
    }
  }

  override fun getItemCount(): Int = dataSource?.rowCount() ?: 0

  override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): RowHolder {
    val rowView = MatrixGridRowView(parent.context)
    return RowHolder(rowView)
  }

  override fun onBindViewHolder(holder: RowHolder, position: Int) {
    bindHolder(holder, position)
  }

  override fun onBindViewHolder(holder: RowHolder, position: Int, payloads: MutableList<Any>) {
    if (payloads.contains(PAYLOAD_SCROLL_X)) {
      holder.rowView.translationX = -scrollX.toFloat()
      return
    }
    bindHolder(holder, position)
  }

  private fun bindHolder(holder: RowHolder, position: Int) {
    val row = dataSource?.rowAt(position) ?: return
    holder.rowView.layoutParams =
      RecyclerView.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, rowHeight)
    holder.rowView.configure(columns, theme)
    holder.rowView.bind(
      row = row,
      columns = columns,
      theme = theme,
      scrollX = scrollX,
      onCellPress = onCellPress,
      onCellLongPress = onCellLongPress,
    )
  }

  fun scrollableContentWidth(columns: List<ColumnDef>): Int {
    return columns.drop(1).sumOf { it.width }
  }

  class RowHolder(val rowView: MatrixGridRowView) : RecyclerView.ViewHolder(rowView)

  companion object {
    private const val PAYLOAD_SCROLL_X = "scrollX"

    private fun defaultTheme(): MatrixGridTheme {
      return MatrixGridTheme(
        backgroundColor = 0xFFFFFFFF.toInt(),
        headerBackgroundColor = 0xFFF5F6F8.toInt(),
        headerTextColor = 0xFF666666.toInt(),
        cellTextColor = 0xFF1A1A1A.toInt(),
        borderColor = 0xFFE8E8E8.toInt(),
        riseColor = 0xFFE54545.toInt(),
        fallColor = 0xFF00A854.toInt(),
        flatColor = 0xFF999999.toInt(),
        fontSizePx = 15f,
        minFontSizePx = 12f,
      )
    }
  }
}
