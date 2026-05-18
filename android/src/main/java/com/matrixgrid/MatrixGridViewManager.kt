package com.matrixgrid

import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.ReadableMap
import com.facebook.react.module.annotations.ReactModule
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManagerDelegate
import com.facebook.react.uimanager.annotations.ReactProp
import com.facebook.react.viewmanagers.MatrixGridViewManagerDelegate
import com.facebook.react.viewmanagers.MatrixGridViewManagerInterface

@ReactModule(name = MatrixGridViewManager.NAME)
class MatrixGridViewManager :
  SimpleViewManager<MatrixGridView>(),
  MatrixGridViewManagerInterface<MatrixGridView> {
  private val delegate: ViewManagerDelegate<MatrixGridView> =
    MatrixGridViewManagerDelegate(this)

  override fun getDelegate(): ViewManagerDelegate<MatrixGridView> = delegate

  override fun getName(): String = NAME

  override fun createViewInstance(context: ThemedReactContext): MatrixGridView {
    return MatrixGridView(context).apply {
      setOnVisibleRangeChangeListener({})
    }
  }

  @ReactProp(name = "columns")
  override fun setColumns(view: MatrixGridView?, value: ReadableArray?) {
    view?.setColumns(value)
  }

  @ReactProp(name = "rowsJson")
  override fun setRowsJson(view: MatrixGridView?, value: String?) {
    view?.setRowsJson(value)
  }

  @ReactProp(name = "rowHeight")
  override fun setRowHeight(view: MatrixGridView?, value: Float) {
    view?.setRowHeight(value)
  }

  @ReactProp(name = "headerHeight")
  override fun setHeaderHeight(view: MatrixGridView?, value: Float) {
    view?.setHeaderHeight(value)
  }

  @ReactProp(name = "theme")
  override fun setTheme(view: MatrixGridView?, value: ReadableMap?) {
    view?.setTheme(value)
  }

  override fun patchRows(view: MatrixGridView?, patchesJson: String?) {
    view?.patchRows(patchesJson)
  }

  override fun scrollToRow(view: MatrixGridView?, rowId: String?, animated: Boolean) {
    view?.scrollToRow(rowId, animated)
  }

  override fun setSort(view: MatrixGridView?, columnId: String?, direction: String?) {
    view?.setSort(columnId, direction)
  }

  companion object {
    const val NAME = "MatrixGridView"
  }
}
