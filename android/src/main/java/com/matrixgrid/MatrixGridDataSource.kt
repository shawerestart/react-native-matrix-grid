package com.matrixgrid

internal class MatrixGridDataSource {
  private val rowsById = LinkedHashMap<String, RowData>()
  private val displayOrder = ArrayList<String>()

  var sortColumnId: String? = null
    private set
  var sortDirection: String = "asc"
    private set

  fun setRows(rows: List<RowData>) {
    rowsById.clear()
    displayOrder.clear()
    rows.forEach { row ->
      rowsById[row.id] = row
      displayOrder.add(row.id)
    }
  }

  fun rowCount(): Int = displayOrder.size

  fun rowIdAt(index: Int): String? = displayOrder.getOrNull(index)

  fun rowAt(index: Int): RowData? {
    val rowId = rowIdAt(index) ?: return null
    return rowsById[rowId]
  }

  fun indexOf(rowId: String): Int = displayOrder.indexOf(rowId)

  fun patch(
    patches: List<RowPatch>,
    columns: List<ColumnDef>,
  ): Set<Int> {
    val changedIndices = LinkedHashSet<Int>()
    patches.forEach { patch ->
      val existing = rowsById[patch.rowId] ?: return@forEach
      val mergedCells = existing.cells.toMutableMap()
      patch.cells.forEach { (columnId, value) ->
        mergedCells[columnId] = value
      }
      rowsById[patch.rowId] = existing.copy(cells = mergedCells)
      val index = displayOrder.indexOf(patch.rowId)
      if (index >= 0) {
        changedIndices.add(index)
      }
    }

    if (sortColumnId != null && changedIndices.isNotEmpty()) {
      sort(sortColumnId!!, sortDirection, columns)
      return displayOrder.indices.toSet()
    }

    return changedIndices
  }

  fun sort(columnId: String, direction: String, columns: List<ColumnDef>) {
    sortColumnId = columnId
    sortDirection = direction

    val column = columns.find { it.id == columnId }
    val ascending = direction == "asc"
    val comparator = rowComparator(columnId, column?.cellType ?: "text", ascending)

    displayOrder.sortWith(comparator)
  }

  private fun rowComparator(
    columnId: String,
    cellType: String,
    ascending: Boolean,
  ): Comparator<String> {
    val numeric = cellType == "number" || cellType == "price" || cellType == "percent"
    val multiplier = if (ascending) 1 else -1

    return Comparator { leftId, rightId ->
      val leftValue = rowsById[leftId]?.cells?.get(columnId) ?: ""
      val rightValue = rowsById[rightId]?.cells?.get(columnId) ?: ""
      val result =
        if (numeric) {
          parseNumber(leftValue).compareTo(parseNumber(rightValue))
        } else {
          leftValue.compareTo(rightValue, ignoreCase = true)
        }
      multiplier * result
    }
  }

  private fun parseNumber(value: String): Double {
    return value
      .replace("%", "")
      .replace(",", "")
      .trim()
      .toDoubleOrNull() ?: 0.0
  }
}

internal data class RowPatch(
  val rowId: String,
  val cells: Map<String, String>,
)
