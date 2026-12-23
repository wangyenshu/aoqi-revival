// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.dialog.common.strategy
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.event.StateChangeEvent;
   import flash.utils.getDefinitionByName;
   import mmo.common.aoqi.core.AQGSubPanel;
   import mmo.loader.CompactDomain;

   public class AQGSubPanelStrategyList extends AQGSubPanelStrategyBase
   {
      protected var _selectController:Controller;
      protected var _showConfigIds:Array;
      protected var _lastIndex:Number = -1;
      protected var _lastConfigIndex:Number = -1;
      public function AQGSubPanelStrategyList(param1:Array, param2:CompactDomain, param3:Object = null)
      {
         super(param1,param2,param3);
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
      protected function defaultRender(param1:Number, param2:GComponent) : void
      {
         
      }
      override protected function $invalidateData() : void
      {
         
      }
      protected function getDefaultShowConfigId() : Number
      {
         return 0;
      }
      override protected function getItemByConfigIndex(param1:Number) : GComponent
      {
         return null;
      }
      override protected function selectTabByConfig(param1:*) : Boolean
      {
         return false;
      }
      protected function onTabStateChanged(param1:StateChangeEvent) : void
      {
         
      }
      protected function $onTabStateChanged() : Boolean
      {
         return false;
      }
      override public function dispose() : void
      {
         
      }
   }
}
