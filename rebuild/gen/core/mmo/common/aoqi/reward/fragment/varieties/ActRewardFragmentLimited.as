// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment.varieties
{
   import com.adobe.utils.StringUtil;
   
   public class ActRewardFragmentLimited extends ActRewardFragmentDuo
   {
      
      public static const LIMITED:String = "limited";
      
      public static const DAY:String = "day";
      
      public static const WEEK:String = "week";
      
      public static const MONTH:String = "month";
      
      public static const PERIOD:String = "period";
      
      public static const TOTAL:String = "total";
      
      public static const ALL_TYPES:Array = [DAY,WEEK,MONTH,PERIOD,TOTAL];
      
      private static const ALL_TYPES_DESC:Array = ["日","周","月","期","总"];
      
      private var _cycleType:String = "total";
      
      public function ActRewardFragmentLimited(param1:String)
      {
         super();
         this._cycleType = StringUtil.isNullOrEmpty(param1) ? TOTAL : param1;
      }
      
      override public function toString() : String
      {
         return this.toBundleString();
      }
      
      override public function isBeyondConfig() : Boolean
      {
         return _dataP.asInt >= _configP.asInt;
      }
      
      public function toRawString(param1:Boolean = false) : String
      {
         return (param1 ? (_configP.asInt - _dataP.asInt).toString() : _dataP.asInt.toString()) + "/" + _configP.asInt.toString();
      }
      
      public function toBundleString() : String
      {
         var _loc1_:String = ALL_TYPES_DESC[ALL_TYPES.indexOf(this._cycleType)];
         return _loc1_ + "限" + this.toRawString(false);
      }
      
      public function get remainTimes() : int
      {
         return Math.max(0,_configP.asInt - _dataP.asInt);
      }
      
      public function get validity() : Boolean
      {
         return _configP.asInt > 0;
      }
   }
}

