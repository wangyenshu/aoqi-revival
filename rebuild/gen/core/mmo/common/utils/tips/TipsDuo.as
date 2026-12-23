// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   
   public class TipsDuo
   {
      
      private var _target:InteractiveObject = null;
      
      private var _tips:DisplayObject = null;
      
      private var _removeType:int = 0;
      
      private var _processing:Boolean;
      
      public function TipsDuo(param1:InteractiveObject, param2:int)
      {
         super();
         this._target = param1;
         this._removeType = param2;
         this._processing = true;
      }
      
      public function get target() : InteractiveObject
      {
         return this._target;
      }
      
      public function get tips() : DisplayObject
      {
         return this._tips;
      }
      
      public function get removeType() : int
      {
         return this._removeType;
      }
      
      public function isProcessing() : Boolean
      {
         return this._processing;
      }
      
      public function setTips(param1:DisplayObject) : void
      {
         this._tips = param1;
         this._processing = false;
      }
      
      public function dispose() : void
      {
         this._target = null;
         this._tips = null;
      }
   }
}

