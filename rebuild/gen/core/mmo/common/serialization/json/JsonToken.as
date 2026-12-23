// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.serialization.json
{
   public class JsonToken
   {
      
      private var _type:int;
      
      private var _value:Object;
      
      public function JsonToken(param1:int = -1, param2:Object = null)
      {
         super();
         this._type = param1;
         this._value = param2;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function set type(param1:int) : void
      {
         this._type = param1;
      }
      
      public function get value() : Object
      {
         return this._value;
      }
      
      public function set value(param1:Object) : void
      {
         this._value = param1;
      }
   }
}

