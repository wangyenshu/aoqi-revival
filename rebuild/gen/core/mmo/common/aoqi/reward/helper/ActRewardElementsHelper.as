// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.helper
{
   import com.adobe.utils.ArrayUtil;
   
   public class ActRewardElementsHelper
   {
      
      public function ActRewardElementsHelper()
      {
         super();
      }
      
      public static function checkElements(param1:String, param2:Array, param3:String = "_") : Boolean
      {
         var _loc4_:Array = param1.split(param3);
         return ArrayUtil.containsAll(_loc4_,param2);
      }
      
      public static function findPriorElement(param1:String, param2:Array, param3:String = "_") : String
      {
         var key:String = param1;
         var elements:Array = param2;
         var splitter:String = param3;
         var allContains:Array = elements.filter(function(param1:String, ... rest):Boolean
         {
            return ActRewardElementsHelper.checkElements(key,[param1],splitter);
         });
         return allContains.length > 0 ? allContains[0] : "";
      }
   }
}

