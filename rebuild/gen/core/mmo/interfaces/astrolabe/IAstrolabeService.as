// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.astrolabe
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetAstrolabe;
   import mmo.interfaces.pet.data.PetAstrolabeTraceSlot;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IAstrolabeService extends IInitService
   {
      
      function showGuidePanel() : void;
      
      function showOperationPanel(param1:int) : void;
      
      function getTraceDefine(param1:int) : IAstrolabeTraceDefine;
      
      function getTraceSlotIcon(param1:PetAstrolabeTraceSlot, param2:Boolean = true) : Sprite;
      
      function getAstrolabeView(param1:PetAstrolabe, param2:PetBriefInfo = null, param3:Boolean = false) : Sprite;
      
      function showLightAllPanel(param1:PetBriefInfo) : void;
      
      function showBreakthroughPanel(param1:PetBriefInfo) : void;
      
      function isPetNeedLightAll(param1:PetBriefInfo) : Boolean;
      
      function isPetAlreadyLightAll(param1:PetBriefInfo, param2:Boolean = false) : Boolean;
      
      function getBattleProperty(param1:PetAstrolabe) : IBattlePropertySource;
   }
}

