// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment
{
   import mmo.common.aoqi.reward.fragment.varieties.ActRewardFragmentDuo;
   import mmo.common.aoqi.reward.fragment.varieties.ActRewardFragmentLimited;
   import mmo.common.aoqi.reward.helper.ActRewardElementsHelper;
   
   public class ActRewardFragmentFactory
   {
      
      private static const LIMITED_SET:Array = [{
         "type":ActRewardFragmentLimited.DAY,
         "key":"dl"
      },{
         "type":ActRewardFragmentLimited.WEEK,
         "key":"wl"
      },{
         "type":ActRewardFragmentLimited.MONTH,
         "key":"ml"
      },{
         "type":ActRewardFragmentLimited.PERIOD,
         "key":"pl"
      },{
         "type":ActRewardFragmentLimited.TOTAL,
         "key":"tl"
      }];
      
      public function ActRewardFragmentFactory()
      {
         super();
      }
      
      public static function create(param1:String) : IActRewardFragment
      {
         var _loc2_:IActRewardFragment = null;
         if(ActRewardElementsHelper.checkElements(param1,[ActRewardFragmentLimited.LIMITED]))
         {
            _loc2_ = new ActRewardFragmentLimited(ActRewardElementsHelper.findPriorElement(param1,ActRewardFragmentLimited.ALL_TYPES));
         }
         else
         {
            _loc2_ = new ActRewardFragmentDuo();
         }
         return _loc2_;
      }
      
      public static function createLimitedByBundle(param1:String) : ActRewardFragmentLimited
      {
         var _loc2_:int = parseInt(param1.split(":")[0]);
         var _loc3_:int = parseInt(param1.split(":")[1]);
         var _loc4_:ActRewardFragmentLimited = new ActRewardFragmentLimited(LIMITED_SET[_loc2_]["type"]);
         _loc4_.bindServerKey(LIMITED_SET[_loc2_]["key"]);
         _loc4_.setConfig(_loc3_);
         return _loc4_;
      }
   }
}

