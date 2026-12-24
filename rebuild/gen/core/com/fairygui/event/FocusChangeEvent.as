// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.event
{
   import com.fairygui.GObject;
   import flash.events.Event;
   
   public class FocusChangeEvent extends Event
   {
      
      public static const CHANGED:String = "focusChanged";
      
      private var _oldFocusedObject:GObject;
      
      private var _newFocusedObject:GObject;
      
      public function FocusChangeEvent(param1:String, param2:GObject, param3:GObject)
      {
         super(param1,false,false);
         this._oldFocusedObject = param2;
         this._newFocusedObject = param3;
      }
      
      final public function get oldFocusedObject() : GObject
      {
         return this._oldFocusedObject;
      }
      
      final public function get newFocusedObject() : GObject
      {
         return this._newFocusedObject;
      }
      
      override public function clone() : Event
      {
         return new FocusChangeEvent(type,this._oldFocusedObject,this._newFocusedObject);
      }
   }
}

