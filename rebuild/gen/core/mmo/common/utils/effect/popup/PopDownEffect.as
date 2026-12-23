// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.effect.popup
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   
   public class PopDownEffect implements IDispose
   {
      
      private var _bitmap:Bitmap;
      
      private var _callback:Function;
      
      public function PopDownEffect(param1:DisplayObject, param2:int, param3:int, param4:Number = 0.2, param5:Function = null)
      {
         super();
         if(param1.parent == null)
         {
            return;
         }
         this._callback = param5;
         var _loc6_:Rectangle = DisplayUtil.getActualBounds(param1);
         this._bitmap = DisplayUtil.replaceAsBitmap(param1);
         if(this._bitmap == null)
         {
            return;
         }
         TweenLite.to(this._bitmap,param4,{
            "x":param2 + _loc6_.x,
            "y":param3 + _loc6_.y,
            "scaleX":0.1,
            "scaleY":0.1,
            "onComplete":this.onComplete,
            "onCompleteParams":[param1],
            "ease":Back.easeIn
         });
      }
      
      public function dispose() : void
      {
         if(this._bitmap != null)
         {
            TweenLite.killTweensOf(this._bitmap);
            DisplayUtil.stopAndRemove(this._bitmap);
            this._bitmap = null;
         }
         this._callback = null;
      }
      
      private function onComplete(param1:DisplayObject) : void
      {
         if(this._callback != null)
         {
            this._callback.apply(null,[param1]);
         }
         this.dispose();
      }
   }
}

