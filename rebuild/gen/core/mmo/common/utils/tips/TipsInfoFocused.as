// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.geom.Point;
   import mmo.common.utils.effect.appear.AppearEffect;
   
   public class TipsInfoFocused extends TipsInfo
   {
      
      protected var _tips:InteractiveObject;
      
      private var _fixedTipPosPt:Point;
      
      public function TipsInfoFocused(param1:InteractiveObject, param2:InteractiveObject, param3:uint, param4:int, param5:Class = null, param6:Boolean = false, param7:Point = null, param8:Function = null)
      {
         this._tips = param2;
         this._fixedTipPosPt = param7;
         super(param1,"",param3,param4,param5);
         this._afterShown = param8;
      }
      
      public function get fixedTipPosPt() : Point
      {
         return this._fixedTipPosPt;
      }
      
      override public function popUp(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:int, param6:int, param7:Function = null) : void
      {
         this._callback = param7;
         param1.mouseChildren = true;
         this._effect = new AppearEffect(param1,param2,param5,param6,param7);
      }
      
      public function get tips() : InteractiveObject
      {
         return this._tips;
      }
   }
}

