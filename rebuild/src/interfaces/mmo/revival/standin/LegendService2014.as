// REVIVAL: a stand-in written by tools/gen_standins.py: 传说技 came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.legend.ILegendItem;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendItemLevelDefine;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.legend.ILegendStone;

   public class LegendService2014 extends EventDispatcher implements ILegendService
   {
      public function LegendService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel(param1:int = -1, param2:int = -1, param3:int = -1, param4:Function = null) : void
      {
         if(param4 != null)
         {
            try
            {
               param4();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showPerfectPanel() : void
      {
      }

      public function showLegendSkillIntroPanel() : void
      {
      }

      public function showLegendStonePreviewPanel() : void
      {
      }

      public function showUpgradeBonusPanel() : void
      {
      }

      public function getItemsAll() : Vector.<ILegendItem>
      {
         return new Vector.<ILegendItem>();
      }

      public function getItemDefine(param1:int) : ILegendItemDefine
      {
         return null;
      }

      public function getItemDefinesAll() : Vector.<ILegendItemDefine>
      {
         return new Vector.<ILegendItemDefine>();
      }

      public function getStonesAll() : Vector.<ILegendStone>
      {
         return new Vector.<ILegendStone>();
      }

      public function getStoneIcon(param1:ILegendItemLevelDefine, param2:Object = null) : Sprite
      {
         return null;
      }

      public function getRecommendStone(param1:int, param2:Object = null) : Sprite
      {
         return null;
      }

      public function getSkillTips(param1:int, param2:Object, param3:Boolean, param4:Object = null) : Sprite
      {
         return null;
      }

      public function getItemTips(param1:Object, param2:Object = null) : Sprite
      {
         return null;
      }
   }
}
