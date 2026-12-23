// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.system.ApplicationDomain;
   
   public class InstanceUtil
   {
      
      public function InstanceUtil()
      {
         super();
      }
      
      public static function getInstance(param1:String, param2:ApplicationDomain) : *
      {
         var _loc3_:* = null;
         if(param2.hasDefinition(param1))
         {
            _loc3_ = new (param2.getDefinition(param1))();
         }
         return _loc3_;
      }
   }
}

