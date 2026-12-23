// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class PetProgressionEquipment extends PetProgression
   {
      
      private var _sequence:String = "";
      
      public function PetProgressionEquipment(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionEquipment
      {
         var _loc1_:PetProgressionEquipment = new PetProgressionEquipment(raceId);
         _loc1_._sequence = this._sequence;
         return _loc1_;
      }
      
      override public function get effective() : Boolean
      {
         return !StringUtil.isNullOrEmpty(this._sequence) && this._sequence != "0,0,0";
      }
      
      public function setSeq(param1:String) : Boolean
      {
         if(Boolean(param1) && this._sequence != param1)
         {
            this._sequence = param1;
            dirt();
            return true;
         }
         return false;
      }
      
      public function get sequence() : String
      {
         return this._sequence;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var _loc1_:IEquipment4PetService = ServiceContainer.getService(IEquipment4PetService);
         return _loc1_.getBattlePropertyBySeq(this._sequence,raceId);
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:IEquipment4PetService = ServiceContainer.getService(IEquipment4PetService);
         return _loc1_.getBattlePowerBySeq(this._sequence,raceId);
      }
      
      override protected function runBattlePowerMax() : int
      {
         var maxEquipmentSeq:String;
         var svc:IEquipment4PetService;
         var pddi:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         if(!pddi.isGodJob() || pddi.isShenYun())
         {
            return 0;
         }
         maxEquipmentSeq = pddi.recYuanSou.split(",").map(function(param1:String, ... rest):String
         {
            return param1 + "|0|6";
         }).join(",");
         svc = ServiceContainer.getService(IEquipment4PetService);
         return svc.getBattlePowerBySeq(maxEquipmentSeq,raceId);
      }
   }
}

