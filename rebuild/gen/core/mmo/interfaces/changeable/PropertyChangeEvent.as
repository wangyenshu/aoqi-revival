// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.Event;
   
   public class PropertyChangeEvent extends Event
   {
      
      public static const onPropertyChanged:* = "onPropertyChanged";
      
      private var _property:String;
      
      private var _orgValue:Object;
      
      private var _newValue:Object;
      
      public function PropertyChangeEvent(param1:String, param2:String, param3:Object, param4:Object, param5:Boolean = false, param6:Boolean = false)
      {
         super(param1,param5,param6);
         this._property = param2;
         this._orgValue = param3;
         this._newValue = param4;
      }
      
      public function get property() : String
      {
         return this._property;
      }
      
      public function get orgValue() : Object
      {
         return this._orgValue;
      }
      
      public function get newValue() : Object
      {
         return this._newValue;
      }
   }
}

