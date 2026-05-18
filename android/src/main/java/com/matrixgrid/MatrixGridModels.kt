package com.matrixgrid

internal data class ColumnDef(
  val id: String,
  val title: String,
  val width: Int,
  val align: String = "left",
  val sortable: Boolean = false,
  val cellType: String = "text",
)

internal data class RowData(
  val id: String,
  val cells: Map<String, String>,
)

internal data class MatrixGridTheme(
  val backgroundColor: Int,
  val headerBackgroundColor: Int,
  val headerTextColor: Int,
  val cellTextColor: Int,
  val borderColor: Int,
  val riseColor: Int,
  val fallColor: Int,
  val flatColor: Int,
  val fontSizePx: Float,
  val minFontSizePx: Float,
)
