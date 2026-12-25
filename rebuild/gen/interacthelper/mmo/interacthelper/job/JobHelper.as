// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.job
{
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class JobHelper
   {
      
      public function JobHelper()
      {
         super();
      }
      
      public static function addByPetDict(param1:*, param2:PetDictionaryDataItem, param3:Number = 1, param4:ApplicationDomain = null, param5:Boolean = true) : void
      {
         DisplayUtil.clearContainer(param1);
         new JobIcon(param1,param2.jobs,[param2.secondaryJob]).add(param3,param4,param5);
      }
      
      public static function add(param1:*, param2:Array, param3:Array, param4:Number = 1, param5:ApplicationDomain = null, param6:Boolean = true, param7:Function = null) : void
      {
         DisplayUtil.clearContainer(param1);
         new JobIcon(param1,param2,param3).add(param4,param5,param6,false,param7);
      }
   }
}

