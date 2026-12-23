// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.effect.fade
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   
   public class FadeInEffect implements IDispose
   {
      
      private var _container:DisplayObjectContainer;
      
      private var _content:DisplayObject;
      
      private var _callback:Function;
      
      private var _bitmap:Bitmap;
      
      public function FadeInEffect(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:Number = 0.2, param6:Function = null)
      {
         super();
         this._container = param1;
         this._content = param2;
         this._callback = param6;
         this._content.x = param3;
         this._content.y = param4;
         var _loc7_:Rectangle = DisplayUtil.getActualBounds(param2);
         this._bitmap = DisplayUtil.cacheAsBitmap(param2);
         if(this._bitmap == null)
         {
            this.onComplete(this._content);
            return;
         }
         this._bitmap.alpha = 0;
         this._bitmap.x = param3 + _loc7_.x + this._content.width * 0.03;
         this._bitmap.y = param4 + _loc7_.y + this._content.height * 0.03;
         this._bitmap.scaleX = this._bitmap.scaleY = 0.94;
         param1.addChild(this._bitmap);
         TweenLite.to(this._bitmap,param5,{
            "x":param3 + _loc7_.x,
            "y":param4 + _loc7_.y,
            "alpha":0.95,
            "scaleX":1,
            "scaleY":1,
            "onComplete":this.onComplete,
            "onCompleteParams":[param2],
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
         this._container = null;
         this._content = null;
         this._callback = null;
      }
      
      private function onComplete(param1:DisplayObject) : void
      {
         this._container.addChild(this._content);
         if(this._callback != null)
         {
            this._callback.apply(null,[param1]);
            this._callback = null;
         }
         this.dispose();
      }
   }
}

