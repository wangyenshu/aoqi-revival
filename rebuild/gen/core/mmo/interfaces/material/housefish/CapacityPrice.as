// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.housefish
{
   public class CapacityPrice
   {
      
      public static const MONEY_MAX:int = 7;
      
      public static const DIAMOND_MAX:int = 8;
      
      public static const START_CAPACITY:int = 5;
      
      public static const START_BIRTH:int = 10;
      
      private var _type:int;
      
      private var _time:int;
      
      private var _price:int;
      
      private var _capacity:int;
      
      private var _birth:int;
      
      private var _ext:String;
      
      public function CapacityPrice(param1:int, param2:int, param3:int, param4:int, param5:int, param6:String)
      {
         super();
         this._type = param1;
         this._time = param2;
         this._price = param3;
         this._capacity = param4;
         this._birth = param5;
         this._ext = param6;
      }
      
      public function get moneyType() : int
      {
         return this._type;
      }
      
      public function get doneTime() : int
      {
         return this._time;
      }
      
      public function get moneyPrice() : int
      {
         return this._price;
      }
      
      public function get incCapacity() : int
      {
         return this._capacity;
      }
      
      public function get incBirth() : int
      {
         return this._birth;
      }
      
      public function get extLimit() : String
      {
         return this._ext;
      }
   }
}

