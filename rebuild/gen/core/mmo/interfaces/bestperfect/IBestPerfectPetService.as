// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.bestperfect
{
   import mmo.interfaces.IInitService;
   
   public interface IBestPerfectPetService extends IInitService
   {
      
      function showBestPerfectPetPanelByConfig(param1:int, param2:Boolean = true) : void;
      
      function showCheckAllBestPerfectPetPanel() : void;
      
      function getInfoByConfigId(param1:int) : BestPerfectInfo;
      
      function isDianFengOnline() : Boolean;
      
      function showFreePerfectPanel(param1:int, param2:int, param3:int = 0, param4:String = null) : void;
      
      function isPetAlmostPerfect(param1:int) : Boolean;
   }
}

