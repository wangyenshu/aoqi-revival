// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pethatch
{
   import mmo.interfaces.IInitService;
   
   public interface IPetHatch extends IInitService
   {
      
      function showHatchEggPanel() : void;
      
      function showHatchPetTips() : void;
      
      function getHatchInfos() : Array;
      
      function getHatchInfoBySlotId(param1:int) : HatchEggInfo;
   }
}

