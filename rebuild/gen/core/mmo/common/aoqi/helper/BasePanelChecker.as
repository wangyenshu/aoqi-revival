// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.helper
{
   import mmo.loader.LoaderContainer;
   
   public class BasePanelChecker
   {
      
      public function BasePanelChecker()
      {
         super();
      }
      
      public static function findFirstParentBelongToType(param1:*, param2:Class) : *
      {
         if(param1 is param2)
         {
            return param1;
         }
         var _loc3_:* = param1.parent;
         while(_loc3_ != null && _loc3_ != LoaderContainer.instance.stage)
         {
            if(_loc3_ != null && _loc3_ is param2)
            {
               return _loc3_;
            }
            _loc3_ = _loc3_.parent;
         }
         return null;
      }
      
      public static function checkBelongToType(param1:*, param2:Class) : Boolean
      {
         return BasePanelChecker.findFirstParentBelongToType(param1,param2) != null;
      }
   }
}

