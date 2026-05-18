package com.matrixgrid

import android.content.Context
import android.widget.LinearLayout

internal class MatrixGridRowView(context: Context) : LinearLayout(context) {
  private val cellViews = mutableListOf<MatrixGridCellView>()

  init {
    orientation = HORIZONTAL
    clipChildren = true
    clipToPadding = true
  }

  fun configure(columns: List<ColumnDef>, theme: MatrixGridTheme) {
    val scrollableColumns = columns.drop(1)
    if (cellViews.size == scrollableColumns.size) {
      cellViews.forEach { it.applyTheme(theme) }
      return
    }

    removeAllViews()
    cellViews.clear()

    scrollableColumns.forEach { column ->
      val cell = MatrixGridCellView(context).apply {
        applyTheme(theme)
        layoutParams = LayoutParams(column.width, LayoutParams.MATCH_PARENT)
      }
      cellViews.add(cell)
      addView(cell)
    }
  }

  fun bind(
    row: RowData,
    columns: List<ColumnDef>,
    theme: MatrixGridTheme,
    scrollX: Int,
    onCellPress: (rowId: String, columnId: String) -> Unit,
    onCellLongPress: (rowId: String, columnId: String) -> Unit,
  ) {
    val scrollableColumns = columns.drop(1)
    scrollableColumns.forEachIndexed { index, column ->
      val cell = cellViews[index]
      val rawValue = row.cells[column.id] ?: ""
      cell.bind(rawValue, column, theme, column.cellType)
      cell.setOnClickListener { onCellPress(row.id, column.id) }
      cell.setOnLongClickListener {
        onCellLongPress(row.id, column.id)
        true
      }
    }
    translationX = -scrollX.toFloat()
  }

  fun contentWidth(columns: List<ColumnDef>): Int {
    return columns.drop(1).sumOf { it.width }
  }
}
