// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.dialog.common.strategy
{
   import com.fairygui.GComponent;
   import com.fairygui.GTree;
   import com.fairygui.GTreeNode;
   import com.fairygui.event.ItemEvent;
   import flash.utils.getDefinitionByName;
   import mmo.common.aoqi.core.AQGSubPanel;
   import mmo.loader.CompactDomain;

   public class AQGSubPanelStrategyTree extends AQGSubPanelStrategyBase
   {
      protected var _tabIndex2ConfigIndex:Object;
      protected var _configIndex2TabIndex:Object;
      protected var _tabIndex2Node:Object;
      protected var _lastTabIndex:Number = -1;
      protected var _lastConfigIndex:Number = -1;
      public function AQGSubPanelStrategyTree(param1:Array, param2:CompactDomain, param3:Object = null)
      {
         super(param1,param2,param3);
      }
      public static function calLevel(param1:Number) : Number
      {
         return 0;
      }
      override public function getSelectConfigIndex() : Number
      {
         return 0;
      }
      override protected function initConfigs(param1:Array, param2:Number = 0, param3:Number = 0) : void
      {
         
      }
      override protected function initTabOrTree() : void
      {
         
      }
      override protected function $invalidateData() : void
      {
         
      }
      override protected function selectTabByConfig(param1:*) : Boolean
      {
         return false;
      }
      protected function selectTreeNode(param1:Number) : Boolean
      {
         return false;
      }
      protected function createMenu(param1:Array, param2:GTreeNode, param3:Object) : void
      {
         
      }
      protected function onClickItem(param1:ItemEvent) : void
      {
         
      }
      protected function $onClickItem(param1:Number) : Boolean
      {
         return false;
      }
      protected function defaultTreeProvider(param1:Number, param2:Number) : String
      {
         return null;
      }
      protected function defaultTreeRenderer(param1:GTreeNode, param2:GComponent) : void
      {
         
      }
      protected function getDefaultShowConfigId(param1:Array) : Number
      {
         return 0;
      }
   }
}
