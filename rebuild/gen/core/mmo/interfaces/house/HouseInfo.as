// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   public class HouseInfo
   {
      
      private static var _maxFurnitureIndex:int;
      
      private var _owner:String;
      
      private var _nickName:String;
      
      private var _mainHouseId:int;
      
      private var _currenHouseId:int;
      
      private var _roomName:String;
      
      private var _extData:Object = {};
      
      private var _desc:String;
      
      private var houseService:String;
      
      private var _nickNameCard:String;
      
      public function HouseInfo(param1:String, param2:String, param3:int, param4:String, param5:int, param6:String = "??")
      {
         super();
         this._owner = param1;
         this._nickName = param2;
         this._mainHouseId = param3;
         this._desc = param4;
         this._nickNameCard = param6;
         _maxFurnitureIndex = param5;
      }
      
      public function get maxFurnitureIndex() : int
      {
         return _maxFurnitureIndex;
      }
      
      public function getNextFurnitureIndex() : int
      {
         ++_maxFurnitureIndex;
         return _maxFurnitureIndex;
      }
      
      public function get owner() : String
      {
         return this._owner;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get isInMainHouse() : Boolean
      {
         return this._mainHouseId == this._currenHouseId;
      }
      
      public function get mainHouseId() : int
      {
         return this._mainHouseId;
      }
      
      public function get currentHouseId() : int
      {
         return this._currenHouseId;
      }
      
      public function set currentHouseId(param1:int) : void
      {
         this._currenHouseId = param1;
      }
      
      public function get roomName() : String
      {
         return this._roomName;
      }
      
      public function set roomName(param1:String) : void
      {
         this._roomName = param1;
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
      
      public function set extData(param1:Object) : void
      {
         this._extData = param1;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function clone() : HouseInfo
      {
         var _loc1_:HouseInfo = new HouseInfo(this._owner,this._nickName,this._mainHouseId,this._desc,_maxFurnitureIndex,this._nickNameCard);
         _loc1_._currenHouseId = this._currenHouseId;
         _loc1_._roomName = this._roomName;
         _loc1_._extData = this._extData;
         return _loc1_;
      }
      
      public function get nickNameCard() : String
      {
         return this._nickNameCard;
      }
   }
}

