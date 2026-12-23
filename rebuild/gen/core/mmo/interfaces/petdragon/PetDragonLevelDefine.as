// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petdragon
{
   public class PetDragonLevelDefine
   {
      
      public static const LEVEL_POWERS:Array = [4000,6000,8000,10000];
      
      private var petDragonDefineId:int;
      
      private var level:int;
      
      private var maxSkillValue:int;
      
      private var minSkillValue:int;
      
      public function PetDragonLevelDefine(param1:int, param2:int, param3:int, param4:*)
      {
         super();
         this.petDragonDefineId = param1;
         this.level = param2;
         this.maxSkillValue = param3;
         this.minSkillValue = param4;
      }
      
      public function getPetDragonDefineId() : int
      {
         return this.petDragonDefineId;
      }
      
      public function getLevel() : int
      {
         return this.level;
      }
      
      public function getMaxSkillValue() : int
      {
         return this.maxSkillValue;
      }
      
      public function getMinSkillValue() : int
      {
         return this.minSkillValue;
      }
   }
}

