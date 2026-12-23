// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.furniture
{
   import flash.errors.IllegalOperationError;
   import mmo.interfaces.ServiceContainer;
   import mmo.region.Translator;
   
   public class FurnitureKitInfo
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _description:String;
      
      private var _roomInfos:Object;
      
      private var _houseId:int;
      
      public function FurnitureKitInfo(param1:XML)
      {
         var roomXml:XML = null;
         var furnitures:Vector.<FurnitureKitPartInfo> = null;
         var furnitureXml:XML = null;
         var xml:XML = param1;
         this._roomInfos = {};
         super();
         try
         {
            this._id = xml.@id;
            this._name = xml.@name;
            this._description = xml.@desc;
            this._houseId = xml.houseId;
            for each(roomXml in xml.room)
            {
               furnitures = new Vector.<FurnitureKitPartInfo>();
               for each(furnitureXml in roomXml.furniture)
               {
                  furnitures.push(new FurnitureKitPartInfo(furnitureXml));
               }
               this._roomInfos[roomXml.@id] = furnitures;
            }
         }
         catch(e:Error)
         {
            throw new IllegalOperationError("解析家具套装配置xml出错！");
         }
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get description() : String
      {
         return this._description;
      }
      
      public function get roomInfos() : Object
      {
         return this._roomInfos;
      }
      
      public function getHouseId() : int
      {
         if(this._houseId > 0)
         {
            return this._houseId;
         }
         return 0;
      }
      
      public function isAvailable() : Boolean
      {
         var _loc3_:Vector.<FurnitureKitPartInfo> = null;
         var _loc4_:String = null;
         var _loc5_:UserFurniture = null;
         var _loc6_:FurnitureKitPartInfo = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:UserFurniture = null;
         var _loc1_:IFurnitureService = ServiceContainer.getService(IFurnitureService) as IFurnitureService;
         if(this.getHouseId() > 0)
         {
            _loc5_ = _loc1_.getMyFurnitureById(this.getHouseId());
            if(_loc5_ == null || _loc5_.quantity <= 0)
            {
               return false;
            }
         }
         var _loc2_:Object = {};
         for each(_loc3_ in this._roomInfos)
         {
            for each(_loc6_ in _loc3_)
            {
               _loc7_ = int(_loc2_[_loc6_.furniture.id]);
               _loc7_++;
               _loc2_[_loc6_.furniture.id] = _loc7_;
            }
         }
         for(_loc4_ in _loc2_)
         {
            _loc8_ = int(_loc2_[_loc4_]);
            _loc9_ = _loc1_.getMyMaterialById(int(_loc4_)) as UserFurniture;
            if(_loc9_ == null || _loc9_.quantity < _loc8_)
            {
               return false;
            }
         }
         return true;
      }
   }
}

