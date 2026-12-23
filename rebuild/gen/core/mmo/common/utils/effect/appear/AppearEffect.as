// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.effect.appear
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   
   public class AppearEffect implements IDispose
   {
      
      private var _container:DisplayObjectContainer;
      
      private var _content:DisplayObject;
      
      private var _callback:Function;
      
      public function AppearEffect(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:Function = null)
      {
         super();
         this._container = param1;
         this._content = param2;
         this._callback = param5;
         var _loc6_:Rectangle = DisplayUtil.getActualBounds(param2);
         this._content.x = param3;
         this._content.y = param4;
         this._container.addChild(this._content);
         if(this._callback != null)
         {
            this._callback.apply(null,[param2]);
         }
         this.dispose();
      }
      
      public function dispose() : void
      {
         this._container = null;
         this._content = null;
         this._callback = null;
      }
   }
}

