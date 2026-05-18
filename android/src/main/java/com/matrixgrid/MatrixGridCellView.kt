package com.matrixgrid

import android.content.Context
import android.graphics.Paint
import android.util.TypedValue
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.TextView
internal class MatrixGridCellView(context: Context) : FrameLayout(context) {
  private val textView = TextView(context).apply {
    includeFontPadding = false
    maxLines = 1
    isSingleLine = true
  }

  private var baseFontSizePx = 14f
  private var minFontSizePx = 10f

  init {
    addView(
      textView,
      LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT)
    )
  }

  fun applyTheme(theme: MatrixGridTheme) {
    baseFontSizePx = theme.fontSizePx
    minFontSizePx = theme.minFontSizePx
  }

  fun bind(
    text: String,
    column: ColumnDef,
    theme: MatrixGridTheme,
    cellType: String,
  ) {
    val horizontalPadding = dp(10)
    setPadding(horizontalPadding, 0, horizontalPadding, 0)

    textView.gravity = when (column.align) {
      "right" -> Gravity.CENTER_VERTICAL or Gravity.END
      "center" -> Gravity.CENTER
      else -> Gravity.CENTER_VERTICAL or Gravity.START
    }

    textView.setTextColor(resolveTextColor(text, cellType, theme))
    textView.text = text
    applyShrinkFont(text, column.width - horizontalPadding * 2)
  }

  private fun applyShrinkFont(text: String, maxWidth: Int) {
    if (maxWidth <= 0) {
      textView.setTextSize(TypedValue.COMPLEX_UNIT_PX, baseFontSizePx)
      return
    }

    var sizePx = baseFontSizePx
    textView.setTextSize(TypedValue.COMPLEX_UNIT_PX, sizePx)
    val paint: Paint = textView.paint

    while (sizePx > minFontSizePx && paint.measureText(text) > maxWidth) {
      sizePx -= 1f
      textView.setTextSize(TypedValue.COMPLEX_UNIT_PX, sizePx)
    }
  }

  private fun resolveTextColor(
    text: String,
    cellType: String,
    theme: MatrixGridTheme,
  ): Int {
    if (cellType != "price" && cellType != "percent") {
      return theme.cellTextColor
    }

    val numeric = text.replace("%", "").replace(",", "").trim().toDoubleOrNull()
      ?: return theme.cellTextColor

    return when {
      numeric > 0 -> theme.riseColor
      numeric < 0 -> theme.fallColor
      else -> theme.flatColor
    }
  }

  private fun dp(value: Int): Int {
    return TypedValue.applyDimension(
      TypedValue.COMPLEX_UNIT_DIP,
      value.toFloat(),
      resources.displayMetrics,
    ).toInt()
  }
}
