// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.legend
{
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IInitService;
   
   public interface ILegendService extends IEventDispatcher, IInitService
   {
      
      function showMainPanel(param1:int = -1, param2:int = -1, param3:int = -1, param4:Function = null) : void;
      
      function showPerfectPanel() : void;
      
      function showLegendSkillIntroPanel() : void;
      
      function showLegendStonePreviewPanel() : void;
      
      function showUpgradeBonusPanel() : void;
      
      function getItemsAll() : Vector.<ILegendItem>;
      
      function getItemDefine(param1:int) : ILegendItemDefine;
      
      function getItemDefinesAll() : Vector.<ILegendItemDefine>;
      
      function getStonesAll() : Vector.<ILegendStone>;
      
      function getStoneIcon(param1:ILegendItemLevelDefine, param2:Object = null) : Sprite;
      
      function getRecommendStone(param1:int, param2:Object = null) : Sprite;
      
      function getSkillTips(param1:int, param2:Object, param3:Boolean, param4:Object = null) : Sprite;
      
      function getItemTips(param1:Object, param2:Object = null) : Sprite;
   }
}

