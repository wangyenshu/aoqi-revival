// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.autochess
{
   import mmo.interfaces.IService;
   
   public interface IAutoChessService extends IService
   {
      
      function showAutoChessPanel() : void;
      
      function getPetDataByRaceId(param1:int) : ACPetData;
   }
}

