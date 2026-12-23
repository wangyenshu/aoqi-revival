// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetSacredEquipment;
   import mmo.interfaces.sacredequipment.ISacredEquipmentService;
   
   public class PetProgressionSacredEquipment extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _sacredEquipment:PetSacredEquipment = null;
      
      public function PetProgressionSacredEquipment(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionSacredEquipment
      {
         var _loc1_:PetProgressionSacredEquipment = new PetProgressionSacredEquipment(raceId);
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
      
      public function get sacredEquipment() : PetSacredEquipment
      {
         if(this.effective && this._sacredEquipment == null)
         {
            this._sacredEquipment = PetSacredEquipment.parseDefineStrAllowDefault(this._sequence);
         }
         return this._sacredEquipment;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var _loc1_:ISacredEquipmentService = ServiceContainer.getService(ISacredEquipmentService);
         return _loc1_.getBattleProperty(this.sacredEquipment);
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:ISacredEquipmentService = ServiceContainer.getService(ISacredEquipmentService);
         return _loc1_.getBattlePower(this.sacredEquipment);
      }
      
      override protected function runBattlePowerMax() : int
      {
         if(!this.effective)
         {
            return 0;
         }
         var _loc1_:ISacredEquipmentService = ServiceContainer.getService(ISacredEquipmentService);
         return _loc1_.getMaxBattlePower(this.sacredEquipment);
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._sacredEquipment = null;
      }
   }
}

