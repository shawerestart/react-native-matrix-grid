package com.matrixgrid

import android.view.ViewGroup
import androidx.recyclerview.widget.RecyclerView

internal class MatrixGridFixedAdapter(
  private val onCellPress: (rowId: String, columnId: String) -> Unit,
  private val onCellLongPress: (rowId: String, columnId: String) -> Unit,
) : RecyclerView.Adapter<MatrixGridFixedAdapter.CellHolder>() {
  private var dataSource: MatrixGridDataSource? = null
  private var frozenColumn: ColumnDef? = null
  private var theme: MatrixGridTheme = defaultTheme()
  private var rowHeight: Int = 0

  fun submit(
    dataSource: MatrixGridDataSource,
    frozenColumn: ColumnDef?,
    theme: MatrixGridTheme,
    rowHeight: Int,
  ) {
    this.dataSource = dataSource
    this.frozenColumn = frozenColumn
    this.theme = theme
    this.rowHeight = rowHeight
    notifyDataSetChanged()
  }

  fun notifyPatches(indices: Set<Int>) {
    indices.forEach { index ->
      if (index in 0 until itemCount) {
        notifyItemChanged(index)
      }
    }
  }

  override fun getItemCount(): Int = dataSource?.rowCount() ?: 0

  override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): CellHolder {
    val cell = MatrixGridCellView(parent.context)
    return CellHolder(cell)
  }

  override fun onBindViewHolder(holder: CellHolder, position: Int) {
    val column = frozenColumn ?: return
    val row = dataSource?.rowAt(position) ?: return
    holder.cell.layoutParams = RecyclerView.LayoutParams(column.width, rowHeight)
    holder.cell.applyTheme(theme)
    holder.cell.bind(
      text = row.cells[column.id] ?: "",
      column = column,
      theme = theme,
      cellType = column.cellType,
    )
    holder.cell.setOnClickListener { onCellPress(row.id, column.id) }
    holder.cell.setOnLongClickListener {
      onCellLongPress(row.id, column.id)
      true
    }
  }

  class CellHolder(val cell: MatrixGridCellView) : RecyclerView.ViewHolder(cell)

  companion object {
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
