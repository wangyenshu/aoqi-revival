// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.type
{
   public class ActRewardType extends ActRewardTypeSet
   {
      
      public static var _allValues:Array = [];
      
      public static const BASIC:ActRewardType = create("基础",["Basic"]);
      
      public static const ITEM:ActRewardType = create("物品",["Material","物品","道具","BatchMaterial"]);
      
      public static const STRENGTHEN:ActRewardType = create("强化",["Strengthen","通用强化","通用养成","强化","养成"]);
      
      public static const PET:ActRewardType = create("精灵",[ActRewardPetType.OPEN,ActRewardPetType.GAIN,ActRewardPetType.ITEM,ActRewardPetType.SKIN]);
      
      public static const TITLE:ActRewardType = create("称号",["Title","称号"]);
      
      public static const FUSION_OR:ActRewardType = create("选择",[]);
      
      public static const COMBO_AND:ActRewardType = create("组合",[]);
      
      public static const COMPENSATE:ActRewardType = create("物品补偿",["CompensateMaterial"]);
      
      private var _name:String;
      
      public function ActRewardType(param1:Array)
      {
         super(param1);
      }
      
      private static function create(param1:String, param2:Array) : ActRewardType
      {
         var _loc3_:ActRewardType = new ActRewardType(param2);
         _loc3_._name = param1;
         _allValues.push(_loc3_);
         return _loc3_;
      }
      
      public static function isOthers(param1:String) : Boolean
      {
         return param1.indexOf("Other") == 0;
      }
   }
}

