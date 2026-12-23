// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.pet.battle.BattlePropertySource;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.battle.PetBattlePropertyType;
   
   public class PetDataBaseStats
   {
      
      private static const PROPS:Array = ["物攻种族","魔攻种族","超攻种族","物防种族","魔防种族","超防种族","超物攻种族","超魔攻种族","超物防种族","超魔防种族","速度种族","生命种族","命中率","闪避率","破击率","格挡率","暴击率","防暴率"];
      
      private var _battlePropStr:String;
      
      public function PetDataBaseStats()
      {
         super();
      }
      
      public static function create(param1:String) : PetDataBaseStats
      {
         var _loc2_:PetDataBaseStats = new PetDataBaseStats();
         _loc2_._battlePropStr = param1;
         return _loc2_;
      }
      
      public function getBattleProperty() : IBattlePropertySource
      {
         var bp:BattlePropertySource = null;
         var sValues:Array = null;
         bp = new BattlePropertySource();
         sValues = this._battlePropStr.split("#");
         PROPS.forEach(function(param1:String, param2:int, ... rest):void
         {
            bp.addInto(PetBattlePropertyType.getByName(param1),parseFloat(sValues[param2]));
         });
         return bp;
      }
   }
}

