package com.matrixgrid

import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.WritableMap
import com.facebook.react.uimanager.events.Event

internal class CellPressEvent(
  surfaceId: Int,
  viewTag: Int,
  private val rowId: String,
  private val columnId: String,
) : Event<CellPressEvent>(surfaceId, viewTag) {
  override fun getEventName(): String = EVENT_NAME

  override fun getEventData(): WritableMap {
    return Arguments.createMap().apply {
      putString("rowId", rowId)
      putString("columnId", columnId)
    }
  }

  companion object {
    const val EVENT_NAME = "topCellPress"
  }
}

internal class CellLongPressEvent(
  surfaceId: Int,
  viewTag: Int,
  private val rowId: String,
  private val columnId: String,
) : Event<CellLongPressEvent>(surfaceId, viewTag) {
  override fun getEventName(): String = EVENT_NAME

  override fun getEventData(): WritableMap {
    return Arguments.createMap().apply {
      putString("rowId", rowId)
      putString("columnId", columnId)
    }
  }

  companion object {
    const val EVENT_NAME = "topCellLongPress"
  }
}

internal class SortEvent(
  surfaceId: Int,
  viewTag: Int,
  private val columnId: String,
  private val direction: String,
) : Event<SortEvent>(surfaceId, viewTag) {
  override fun getEventName(): String = EVENT_NAME

  override fun getEventData(): WritableMap {
    return Arguments.createMap().apply {
      putString("columnId", columnId)
      putString("direction", direction)
    }
  }

  companion object {
    const val EVENT_NAME = "topSort"
  }
}

internal class VisibleRangeEvent(
  surfaceId: Int,
  viewTag: Int,
  private val firstRowIndex: Int,
  private val lastRowIndex: Int,
  private val rowIdsJson: String,
) : Event<VisibleRangeEvent>(surfaceId, viewTag) {
  override fun getEventName(): String = EVENT_NAME

  override fun getEventData(): WritableMap {
    return Arguments.createMap().apply {
      putInt("firstRowIndex", firstRowIndex)
      putInt("lastRowIndex", lastRowIndex)
      putString("rowIdsJson", rowIdsJson)
    }
  }

  companion object {
    const val EVENT_NAME = "topVisibleRangeChange"
  }
}
