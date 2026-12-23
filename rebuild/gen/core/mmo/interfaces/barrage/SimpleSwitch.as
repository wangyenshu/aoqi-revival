// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.barrage
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class SimpleSwitch
   {
      
      private var _onFunc:Function;
      
      private var _offFunc:Function;
      
      private var _isOn:Boolean;
      
      private var _mcSwitch:MovieClip;
      
      public function SimpleSwitch(param1:MovieClip, param2:Function, param3:Function)
      {
         super();
         this._onFunc = param2;
         this._offFunc = param3;
         this._mcSwitch = param1;
         param1.buttonMode = true;
         param1.mouseChildren = false;
         param1.addEventListener(MouseEvent.CLICK,this.onClick);
         this._isOn = true;
         this._mcSwitch.gotoAndStop(1);
      }
      
      public function changeState(param1:Boolean) : void
      {
         if(this._isOn == param1)
         {
            return;
         }
         this._isOn = param1;
         if(param1)
         {
            this._mcSwitch.gotoAndStop(1);
            this.applyCallback(this._onFunc);
         }
         else
         {
            this._mcSwitch.gotoAndStop(2);
            this.applyCallback(this._offFunc);
         }
      }
      
      private function onClick(param1:Event) : void
      {
         this.changeState(!this._isOn);
      }
      
      private function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public function get isOn() : Boolean
      {
         return this._isOn;
      }
   }
}

