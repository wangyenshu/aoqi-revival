// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.peticon
{
   import mmo.interfaces.IService;
   
   public interface IPetIcon extends IService
   {
      
      function getPetIcon(param1:int, param2:int = 1, param3:Number = 0, param4:Number = 0, param5:Boolean = true, param6:Boolean = true) : PetIconContainer;
      
      function getPetIconBg(param1:int) : PetIconBgContainer;
   }
}

