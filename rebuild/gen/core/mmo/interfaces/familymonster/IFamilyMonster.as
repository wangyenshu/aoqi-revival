// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymonster
{
   import mmo.interfaces.IInitService;
   
   public interface IFamilyMonster extends IInitService
   {
      
      function showBaiHuGuidePanel() : void;
      
      function enterMonsterScene(param1:int = 0, param2:Boolean = false) : void;
      
      function showFightMonsterSuccPanel(param1:int) : void;
      
      function showRankPanel(param1:int = 0) : void;
      
      function isFinishFightBoss(param1:int) : Boolean;
      
      function showPKPanel() : void;
   }
}

