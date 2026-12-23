// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.PackageItem;
   import flash.system.ApplicationDomain;
   import mmo.common.InstanceUtil;
   import mmo.loader.domain.ApplicationDomainGetter;

   public class CompactDomain
   {
      private static var __revival_one:CompactDomain;
      public static var currentDomain:CompactDomain;
      public function CompactDomain(param1:ApplicationDomain = null, param2:Boolean = false)
      {
         
      }
      public static function getNewTempDomain() : CompactDomain
      {
         if(__revival_one == null)
         {
            __revival_one = new CompactDomain();
         }
         return __revival_one;
      }
      public function setFairyItemData(param1:String, param2:PackageItem) : void
      {
         
      }
      public function setSpineRef(param1:String) : void
      {
         
      }
      public function app() : ApplicationDomain
      {
         return null;
      }
      public function inner() : ApplicationDomain
      {
         return null;
      }
      public function newObj(param1:*, param2:String = "") : *
      {
         return null;
      }
      public function checkHasDefinition(param1:String, param2:Array = null) : Boolean
      {
         return false;
      }
      public function hasDefinition(param1:String, param2:String = "") : Boolean
      {
         return false;
      }
      public function getDefinition(param1:String, param2:String = "") : Object
      {
         return null;
      }
      public function release(param1:Boolean = true) : void
      {
         
      }
   }
}
