package com.matrixgrid

import android.graphics.Color
import com.facebook.react.bridge.ColorPropConverter
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.ReadableMap
import org.json.JSONArray
import org.json.JSONObject

internal object MatrixGridDataParser {
  fun parseColumns(array: ReadableArray?): List<ColumnDef> {
    if (array == null) {
      return emptyList()
    }

    val columns = ArrayList<ColumnDef>(array.size())
    for (index in 0 until array.size()) {
      val map = array.getMap(index) ?: continue
      val id = map.getString("id") ?: continue
      columns.add(
        ColumnDef(
          id = id,
          title = map.getString("title") ?: "",
          width = map.getInt("width"),
          align = if (map.hasKey("align")) map.getString("align") ?: "left" else "left",
          sortable = if (map.hasKey("sortable")) map.getBoolean("sortable") else false,
          cellType = if (map.hasKey("cellType")) map.getString("cellType") ?: "text" else "text",
        )
      )
    }
    return columns
  }

  fun parseRowsJson(json: String?): List<RowData> {
    if (json.isNullOrBlank()) {
      return emptyList()
    }

    val array = JSONArray(json)
    val rows = ArrayList<RowData>(array.length())
    for (index in 0 until array.length()) {
      val objectRow = array.optJSONObject(index) ?: continue
      val id = objectRow.optString("id", index.toString())
      val cellsObject = objectRow.optJSONObject("cells") ?: JSONObject()
      val cells = HashMap<String, String>()
      val keys = cellsObject.keys()
      while (keys.hasNext()) {
        val key = keys.next()
        val value = cellsObject.get(key)
        cells[key] = when (value) {
          JSONObject.NULL -> ""
          is Number -> value.toString()
          else -> value.toString()
        }
      }
      rows.add(RowData(id = id, cells = cells))
    }
    return rows
  }

  fun parseTheme(map: ReadableMap?, context: android.content.Context): MatrixGridTheme {
    val backgroundColor = readColor(map, "backgroundColor", context, Color.WHITE)
    val headerBackgroundColor =
      readColor(map, "headerBackgroundColor", context, 0xFFF5F6F8.toInt())
    val headerTextColor = readColor(map, "headerTextColor", context, 0xFF666666.toInt())
    val cellTextColor = readColor(map, "cellTextColor", context, 0xFF1A1A1A.toInt())
    val borderColor = readColor(map, "borderColor", context, 0xFFE8E8E8.toInt())
    val riseColor = readColor(map, "riseColor", context, 0xFFE54545.toInt())
    val fallColor = readColor(map, "fallColor", context, 0xFF00A854.toInt())
    val flatColor = readColor(map, "flatColor", context, 0xFF999999.toInt())
    val fontSizePx = if (map != null && map.hasKey("fontSize")) {
      map.getDouble("fontSize").toFloat()
    } else {
      15f
    }
    val minFontSizePx = if (map != null && map.hasKey("minFontSize")) {
      map.getDouble("minFontSize").toFloat()
    } else {
      fontSizePx * 0.75f
    }

    return MatrixGridTheme(
      backgroundColor = backgroundColor,
      headerBackgroundColor = headerBackgroundColor,
      headerTextColor = headerTextColor,
      cellTextColor = cellTextColor,
      borderColor = borderColor,
      riseColor = riseColor,
      fallColor = fallColor,
      flatColor = flatColor,
      fontSizePx = fontSizePx,
      minFontSizePx = minFontSizePx,
    )
  }

  fun parsePatchesJson(json: String?): List<RowPatch> {
    if (json.isNullOrBlank()) {
      return emptyList()
    }

    val array = JSONArray(json)
    val patches = ArrayList<RowPatch>(array.length())
    for (index in 0 until array.length()) {
      val patchObject = array.optJSONObject(index) ?: continue
      val rowId = patchObject.optString("rowId", "")
      if (rowId.isEmpty()) {
        continue
      }
      if (rowId.isEmpty()) {
        continue
      }
      val cellsObject = patchObject.optJSONObject("cells") ?: JSONObject()
      val cells = HashMap<String, String>()
      val keys = cellsObject.keys()
      while (keys.hasNext()) {
        val key = keys.next()
        val value = cellsObject.get(key)
        cells[key] =
          when (value) {
            JSONObject.NULL -> ""
            is Number -> value.toString()
            else -> value.toString()
          }
      }
      patches.add(RowPatch(rowId = rowId, cells = cells))
    }
    return patches
  }

  private fun readColor(
    map: ReadableMap?,
    key: String,
    context: android.content.Context,
    fallback: Int,
  ): Int {
    if (map == null || !map.hasKey(key)) {
      return fallback
    }
    return when (map.getType(key)) {
      com.facebook.react.bridge.ReadableType.Map ->
        ColorPropConverter.getColor(map.getMap(key), context) ?: fallback
      com.facebook.react.bridge.ReadableType.Number -> map.getInt(key)
      else -> fallback
    }
  }
}
