// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpackage
{
   import mmo.interfaces.IService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IPetPackage extends IService
   {
      
      function show(param1:int = 0, param2:int = -1, param3:int = -1, param4:int = -1) : void;
      
      function close() : void;
      
      function healMyPets() : void;
      
      function getKeepPetBriefInfo() : PetBriefInfo;
      
      function showWithChooseModule(param1:int, param2:int = 0) : void;
   }
}

