// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.effect.popup
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   
   public class PopUpEffect implements IDispose
   {
      
      private var _container:DisplayObjectContainer;
      
      private var _content:DisplayObject;
      
      private var _callback:Function;
      
      private var _bitmap:Bitmap;
      
      public function PopUpEffect(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:int, param6:int, param7:Number = 0.2, param8:Function = null)
      {
         var _loc9_:Rectangle = null;
         super();
         this._container = param1;
         this._content = param2;
         this._callback = param8;
         this._bitmap = DisplayUtil.cacheAsBitmap(param2);
         if(this._bitmap == null)
         {
            this.onComplete(this._content);
            return;
         }
         this._content.x = param5;
         this._content.y = param6;
         _loc9_ = DisplayUtil.getActualBounds(this._content);
         this._bitmap.x = param3 + _loc9_.x * 0.1;
         this._bitmap.y = param4 + _loc9_.y * 0.1;
         this._bitmap.scaleX = this._bitmap.scaleY = 0.1;
         param1.addChild(this._bitmap);
         param1.mouseChildren = false;
         param1.mouseEnabled = false;
         TweenLite.to(this._bitmap,param7,{
            "x":param5 + _loc9_.x,
            "y":param6 + _loc9_.y,
            "scaleX":1,
            "scaleY":1,
            "onComplete":this.onComplete,
            "onCompleteParams":[param2],
            "ease":Back.easeOut
         });
      }
      
      public function get window() : DisplayObject
      {
         return this._content;
      }
      
      public function adjustTargetPosition(param1:Number, param2:Number, param3:Number = 0.2) : void
      {
         TweenLite.killTweensOf(this._bitmap);
         var _loc4_:Rectangle = DisplayUtil.getActualBounds(this._content);
         this._content.x = param1;
         this._content.y = param2;
         TweenLite.to(this._bitmap,param3,{
            "x":param1 + _loc4_.x,
            "y":param2 + _loc4_.y,
            "scaleX":1,
            "scaleY":1,
            "onComplete":this.onComplete,
            "onCompleteParams":[this._content],
            "ease":Back.easeOut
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
         }
         this.dispose();
      }
   }
}

