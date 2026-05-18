package com.matrixgrid

import android.graphics.Color
import com.facebook.react.module.annotations.ReactModule
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManagerDelegate
import com.facebook.react.uimanager.annotations.ReactProp
import com.facebook.react.viewmanagers.MatrixGridViewManagerInterface
import com.facebook.react.viewmanagers.MatrixGridViewManagerDelegate

@ReactModule(name = MatrixGridViewManager.NAME)
class MatrixGridViewManager : SimpleViewManager<MatrixGridView>(),
  MatrixGridViewManagerInterface<MatrixGridView> {
  private val mDelegate: ViewManagerDelegate<MatrixGridView>

  init {
    mDelegate = MatrixGridViewManagerDelegate(this)
  }

  override fun getDelegate(): ViewManagerDelegate<MatrixGridView>? {
    return mDelegate
  }

  override fun getName(): String {
    return NAME
  }

  public override fun createViewInstance(context: ThemedReactContext): MatrixGridView {
    return MatrixGridView(context)
  }

  @ReactProp(name = "color")
  override fun setColor(view: MatrixGridView?, color: Int?) {
    view?.setBackgroundColor(color ?: Color.TRANSPARENT)
  }

  companion object {
    const val NAME = "MatrixGridView"
  }
}
