// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.pettraining
{
   import mmo.interfaces.house.IHouseDecorator;
   
   public interface IPetTrainingService extends IHouseDecorator
   {
      
      function clickPetTrainingFurnitrue() : void;
      
      function setPackPetTraining(param1:int, param2:Boolean) : void;
      
      function setStoragePetTraining(param1:int, param2:Boolean) : void;
      
      function setPetsVisible(param1:Boolean) : void;
      
      function showPetTrainingPanel() : void;
   }
}

