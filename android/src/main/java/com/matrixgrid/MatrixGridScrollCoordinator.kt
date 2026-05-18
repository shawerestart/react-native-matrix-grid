package com.matrixgrid

internal class MatrixGridScrollCoordinator {
  var scrollX: Int = 0
    private set

  var maxScrollX: Int = 0
    private set

  private val listeners = mutableListOf<() -> Unit>()

  fun setMaxScrollX(value: Int) {
    maxScrollX = maxOf(0, value)
    scrollX = scrollX.coerceIn(0, maxScrollX)
  }

  fun scrollBy(deltaX: Int) {
    if (deltaX == 0) {
      return
    }
    val next = (scrollX - deltaX).coerceIn(0, maxScrollX)
    if (next != scrollX) {
      scrollX = next
      notifyListeners()
    }
  }

  fun addListener(listener: () -> Unit) {
    listeners.add(listener)
  }

  fun removeListener(listener: () -> Unit) {
    listeners.remove(listener)
  }

  private fun notifyListeners() {
    listeners.toList().forEach { it.invoke() }
  }
}
