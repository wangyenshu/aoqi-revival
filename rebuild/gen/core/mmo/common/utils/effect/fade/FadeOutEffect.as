// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.effect.fade
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   
   public class FadeOutEffect implements IDispose
   {
      
      private var _content:DisplayObject;
      
      private var _callback:Function;
      
      private var _bitmap:Bitmap;
      
      public function FadeOutEffect(param1:DisplayObject, param2:Number = 0.2, param3:Function = null)
      {
         super();
         this._content = param1;
         this._callback = param3;
         var _loc4_:Rectangle = DisplayUtil.getActualBounds(param1);
         this._bitmap = DisplayUtil.replaceAsBitmap(param1);
         if(this._bitmap == null)
         {
            return;
         }
         var _loc5_:int = this._content.x - this._content.width * 0.04;
         var _loc6_:int = this._content.y - this._content.height * 0.04;
         TweenLite.to(this._bitmap,param2,{
            "x":_loc5_ + _loc4_.x,
            "y":_loc6_ + _loc4_.y,
            "alpha":0,
            "scaleX":1.08,
            "scaleY":1.082,
            "onComplete":this.onComplete,
            "onCompleteParams":[param1],
            "ease":Linear.easeNone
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

