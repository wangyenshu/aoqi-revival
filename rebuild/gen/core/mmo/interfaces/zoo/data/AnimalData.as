// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo.data
{
   public class AnimalData
   {
      
      private var _raceId:int;
      
      private var _type:int;
      
      private var _num:int;
      
      public function AnimalData(param1:int, param2:int, param3:int)
      {
         super();
         this._raceId = param1;
         this._type = param2;
         this._num = param3;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function set num(param1:int) : void
      {
         this._num = param1;
      }
      
      public function get num() : int
      {
         return this._num;
      }
   }
}

