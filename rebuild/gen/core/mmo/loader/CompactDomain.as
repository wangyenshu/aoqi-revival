// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
// REVIVAL: patched (tools/data/core-patches.json): a shell of the live loader's domain wrapper, filled in: it holds an ApplicationDomain (a new child of the game's own if none is given) and answers app(), inner(), hasDefinition, getDefinition, newObj from it.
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
      private var __revival_app:ApplicationDomain;
      public function CompactDomain(param1:ApplicationDomain = null, param2:Boolean = false)
      {
         this.__revival_app = param1 != null ? param1 : new ApplicationDomain(ApplicationDomain.currentDomain);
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
         return this.__revival_app;
      }
      public function inner() : ApplicationDomain
      {
         return this.__revival_app;
      }
      public function newObj(param1:*, param2:String = "") : *
      {
         var c:Class = param1 as Class;
         if(c == null && param1 is String && this.__revival_app.hasDefinition(param1))
         {
            c = this.__revival_app.getDefinition(param1) as Class;
         }
         return c != null ? new c() : null;
      }
      public function checkHasDefinition(param1:String, param2:Array = null) : Boolean
      {
         return this.__revival_app.hasDefinition(param1);
      }
      public function hasDefinition(param1:String, param2:String = "") : Boolean
      {
         return this.__revival_app.hasDefinition(param1);
      }
      public function getDefinition(param1:String, param2:String = "") : Object
      {
         return this.__revival_app.hasDefinition(param1) ? this.__revival_app.getDefinition(param1) : null;
      }
      public function release(param1:Boolean = true) : void
      {
         
      }
   }
}
