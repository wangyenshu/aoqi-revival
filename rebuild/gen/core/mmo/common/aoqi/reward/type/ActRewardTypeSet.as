// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.type
{
   internal class ActRewardTypeSet
   {
      
      private var _configurableTypes:Array;
      
      public function ActRewardTypeSet(param1:Array)
      {
         super();
         this._configurableTypes = param1;
      }
      
      public function hasMatch(param1:String) : Boolean
      {
         var checkType:String = param1;
         return this._configurableTypes.some(function(param1:*, ... rest):Boolean
         {
            if(param1 is ActRewardTypeSet)
            {
               return param1.hasMatch(checkType);
            }
            return param1 == checkType;
         });
      }
   }
}

