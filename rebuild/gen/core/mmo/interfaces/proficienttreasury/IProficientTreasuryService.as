// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.proficienttreasury
{
   import mmo.interfaces.IService;
   
   public interface IProficientTreasuryService extends IService
   {
      
      function showMainPanel(param1:Boolean = false) : void;
      
      function showSomeOnePanel(param1:String) : void;
      
      function showRecvInvitePanel() : void;
      
      function gainProficient(param1:int, param2:Boolean, param3:Function = null, param4:Array = null) : void;
      
      function isHasInvite() : void;
      
      function isHasBoxOpen() : void;
      
      function playGetBoxMov() : void;
      
      function showHarvestPanel() : void;
   }
}

