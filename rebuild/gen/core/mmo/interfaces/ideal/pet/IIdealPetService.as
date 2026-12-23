// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet
{
   import mmo.interfaces.IInitService;
   
   public interface IIdealPetService extends IInitService
   {
      
      function getFormationPetInfoObject(param1:int, param2:int) : Object;
      
      function getHypotheticalPet(param1:int, param2:Array) : IdealHypotheticalPet;
      
      function getHypotheticalPetBySetId(param1:int, param2:int) : IdealHypotheticalPet;
      
      function hasConfig(param1:int) : Boolean;
   }
}

