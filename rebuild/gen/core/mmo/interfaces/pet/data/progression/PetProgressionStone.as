// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.formation.LegendSkillDefine;
   import mmo.interfaces.pet.battle.BattlePropertySource;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetLegendStone;
   import mmo.interfaces.pet.data.PetLegendStoneSlot;
   
   public class PetProgressionStone extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _stone:PetLegendStone = null;
      
      public function PetProgressionStone(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionStone
      {
         var _loc1_:PetProgressionStone = new PetProgressionStone(raceId);
         _loc1_._sequence = this._sequence;
         return _loc1_;
      }
      
      override public function get effective() : Boolean
      {
         return !StringUtil.isNullOrEmpty(this._sequence);
      }
      
      public function setSeq(param1:String) : Boolean
      {
         if(Boolean(param1) && this._sequence != param1)
         {
            this._sequence = param1;
            this.dirt();
            return true;
         }
         return false;
      }
      
      public function get sequence() : String
      {
         return this._sequence;
      }
      
      public function get stone() : PetLegendStone
      {
         if(this.effective && this._stone == null)
         {
            this._stone = new PetLegendStone(this._sequence);
         }
         return this._stone;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var legendSkill:LegendSkillDefine;
         var battleProperty:BattlePropertySource = null;
         battleProperty = new BattlePropertySource();
         var fSvc:IFormationService = ServiceContainer.getService(IFormationService);
         var pdi:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         if(!pdi.isLegend() || pdi.isShenYun())
         {
            return battleProperty;
         }
         legendSkill = fSvc.getLegendSkillDefineAvailable(pdi.legendSkillNo,this.stone);
         battleProperty.addByEquipmentStyleString(legendSkill.prop);
         this.stone.slots.forEach(function(param1:PetLegendStoneSlot, ... rest):void
         {
            if(param1.isEmpty())
            {
               return;
            }
            battleProperty.addByStandardString(param1.getLegendItemLevelDefine().prop);
         });
         return battleProperty;
      }
      
      override protected function runBattlePower() : int
      {
         var legendSkill:LegendSkillDefine;
         var bp:int = 0;
         bp = 0;
         var fSvc:IFormationService = ServiceContainer.getService(IFormationService);
         var pdi:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         if(!pdi.isLegend() || pdi.isShenYun())
         {
            return bp;
         }
         legendSkill = fSvc.getLegendSkillDefineAvailable(pdi.legendSkillNo,this.stone);
         bp += legendSkill.battlePower;
         this.stone.slots.forEach(function(param1:PetLegendStoneSlot, ... rest):void
         {
            if(param1.isEmpty())
            {
               return;
            }
            bp += param1.getLegendItemLevelDefine().getBattlePowerByRace(raceId);
         });
         return bp;
      }
      
      override protected function runBattlePowerMax() : int
      {
         var _loc1_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         if(_loc1_.isTianQi())
         {
            return 1850;
         }
         if(_loc1_.isLegend())
         {
            return 1350;
         }
         return 0;
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._stone = null;
      }
   }
}

