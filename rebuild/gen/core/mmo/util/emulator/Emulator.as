// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class Emulator extends EventDispatcher
   {
      
      protected var _source:*;
      
      public function Emulator()
      {
         super();
      }
      
      public function get source() : *
      {
         return this._source;
      }
      
      public function set source(param1:*) : void
      {
         this._source = param1;
      }
      
      public function get asGObject() : GObject
      {
         return this._source as GObject;
      }
      
      public function get isGObject() : Boolean
      {
         return this._source is GObject;
      }
      
      override public function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         this._source.addEventListener(param1,param2,param3,param4,param5);
      }
      
      override public function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         this._source.removeEventListener(param1,param2,param3);
      }
      
      override public function dispatchEvent(param1:Event) : Boolean
      {
         return this._source.dispatchEvent(param1);
      }
      
      override public function hasEventListener(param1:String) : Boolean
      {
         return this._source.hasEventListener(param1);
      }
      
      override public function willTrigger(param1:String) : Boolean
      {
         return this._source.willTrigger(param1);
      }
      
      public function get displayObject() : DisplayObject
      {
         if(this.isGObject)
         {
            return this.asGObject.displayObject;
         }
         return this._source;
      }
   }
}

