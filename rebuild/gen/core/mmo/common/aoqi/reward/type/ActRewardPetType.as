// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.type
{
   public class ActRewardPetType extends ActRewardTypeSet
   {
      
      public static var _allValues:Array = [];
      
      public static const OPEN:ActRewardPetType = create("精灵开启",["PetOpen","精灵开启","开启进化"]);
      
      public static const GAIN:ActRewardPetType = create("精灵获得",["PetGain","精灵获得","直接获得"]);
      
      public static const ITEM:ActRewardPetType = create("精灵物品",["PetItem","精灵第二只","第二只"]);
      
      public static const SKIN:ActRewardPetType = create("精灵皮肤",["PetSkin","精灵皮肤","皮肤"]);
      
      private var _name:String;
      
      public function ActRewardPetType(param1:Array)
      {
         super(param1);
      }
      
      private static function create(param1:String, param2:Array) : ActRewardPetType
      {
         var _loc3_:ActRewardPetType = new ActRewardPetType(param2);
         _loc3_._name = param1;
         _allValues.push(_loc3_);
         return _loc3_;
      }
   }
}

