// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   import flash.system.ApplicationDomain;
   
   public class FairyMonsters
   {
      
      private static var config:Object;
      
      public function FairyMonsters()
      {
         super();
      }
      
      private static function initConfig() : void
      {
         if(config != null)
         {
            return;
         }
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyMonsterData") as Class;
         config = _loc1_["data"];
      }
      
      public static function getFairyMonster(param1:int) : FairyMonster
      {
         initConfig();
         return config[param1];
      }
   }
}

