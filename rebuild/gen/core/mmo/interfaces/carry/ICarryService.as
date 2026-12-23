// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.carry
{
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.formation.FormationPetInfo;
   
   public interface ICarryService extends IDownloadInitService
   {
      
      function showSwitchCarriedPetPanel(param1:FormationPetInfo, param2:Boolean = false, param3:Function = null) : void;
   }
}

