// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.aoqiguide
{
   import flash.display.Sprite;
   import mmo.interfaces.IDownloadInitService;
   
   public interface IAoqiGuideService extends IDownloadInitService
   {
      
      function addIcon() : void;
      
      function showMainPanel() : void;
      
      function showPowerTest(param1:int = 0) : void;
      
      function showGoToHitMonsterPanel() : void;
      
      function showUpLevel() : void;
      
      function showUpPotential() : void;
      
      function showUpGift() : void;
      
      function showUpStudy() : void;
      
      function showUpGod() : void;
      
      function showUpAttbute() : void;
      
      function showUpGoldCoin() : void;
      
      function showUpJinDou() : void;
      
      function regPowerBonus(param1:Sprite) : void;
      
      function getMyMaxBattlePower() : int;
      
      function showRecommadPetPanel(param1:int = 0) : void;
      
      function showAXiuTask() : void;
   }
}

