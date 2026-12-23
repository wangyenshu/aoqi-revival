// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.strengthen
{
   import mmo.interfaces.equipment4pet.EInfo;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.material.stargod.StarGodItem;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQSOutDetails
   {
      
      private var _outParams:Object;
      
      public function AQSOutDetails(param1:Object)
      {
         super();
         this._outParams = param1;
      }
      
      public function get params() : Object
      {
         return this._outParams;
      }
      
      public function get petBriefInfo() : PetBriefInfo
      {
         if(this._outParams["pi"] < 0)
         {
            return null;
         }
         var _loc1_:IPetDataService = forSvc(IPetDataService);
         return _loc1_.getPetByPetId(this._outParams["pi"]);
      }
      
      public function get isCompensationBeenChosen() : Boolean
      {
         return this.petBriefInfo == null;
      }
      
      public function get stargodItem() : StarGodItem
      {
         var _loc1_:IStarGodItemService = forSvc(IStarGodItemService);
         return _loc1_.getStarGodItemById(this._outParams["di"]);
      }
      
      public function get equipmentInfo() : EInfo
      {
         var _loc1_:IEquipment4PetService = forSvc(IEquipment4PetService);
         return _loc1_.getEquipmentInfoByDefineId(this._outParams["ei"]);
      }
      
      public function get slotId() : int
      {
         return this._outParams["si"];
      }
      
      public function get badgeSlotId() : int
      {
         return this._outParams["x"];
      }
      
      public function get legendStoneList() : String
      {
         return this._outParams["lis"];
      }
      
      public function get chainIndex() : int
      {
         return this._outParams["i"];
      }
   }
}

