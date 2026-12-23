// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dianfengperfect
{
   import mmo.interfaces.IInitService;
   
   public interface IDianFengPerfectPetService extends IInitService
   {
      
      function showDianFengPerfectPetPanelByConfig(param1:int, param2:Boolean = true) : void;
      
      function showCheckAllDianFengPerfectPetPanel() : void;
      
      function getInfoByConfigId(param1:int) : DianFengPerfectInfo;
      
      function isDianFengOnline() : Boolean;
      
      function showFreePerfectPanel(param1:int, param2:int, param3:int = 0) : void;
      
      function isPetAlmostPerfect(param1:int) : Boolean;
   }
}

