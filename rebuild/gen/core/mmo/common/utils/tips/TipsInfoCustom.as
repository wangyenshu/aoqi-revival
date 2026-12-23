// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import mmo.common.utils.effect.appear.AppearEffect;
   
   public class TipsInfoCustom extends TipsInfo
   {
      
      private var _tips:DisplayObject;
      
      private var _params:Array;
      
      private var _afterShowFunc:Function;
      
      public function TipsInfoCustom(param1:InteractiveObject, param2:DisplayObject, param3:Array, param4:uint, param5:int, param6:Class = null, param7:int = 1, param8:Function = null)
      {
         this._tips = param2;
         this._params = param3;
         this._afterShowFunc = param8;
         super(param1,"",param4,param5,param6,param7);
      }
      
      override public function popUp(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:int, param6:int, param7:Function = null) : void
      {
         if(param2 is Sprite)
         {
            param1.mouseEnabled = (param2 as Sprite).mouseEnabled;
         }
         this._callback = param7;
         this._effect = new AppearEffect(param1,param2,param5,param6,this.afterPop);
      }
      
      override protected function afterPop(param1:DisplayObject) : void
      {
         if(this._tips != null)
         {
            this._tips.visible = true;
         }
         if(this._afterShowFunc != null)
         {
            if(this._params != null)
            {
               this._afterShowFunc.apply(null,[this._params]);
            }
            else
            {
               this._afterShowFunc.apply(null);
            }
         }
         super.afterPop(param1);
      }
      
      public function get tips() : DisplayObject
      {
         return this._tips;
      }
      
      public function get params() : Array
      {
         return this._params;
      }
   }
}

