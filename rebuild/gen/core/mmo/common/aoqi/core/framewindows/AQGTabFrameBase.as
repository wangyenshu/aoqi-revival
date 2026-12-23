// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.core.framewindows
{
   import mmo.common.AlignType;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.dialog.RuleDialog;
   import mmo.common.dialog.common.strategy.AQGSubPanelStrategy;
   import mmo.loader.CompactDomain;
   
   public class AQGTabFrameBase extends AQGPanel
   {
      
      protected var _subPanelStrategy:AQGSubPanelStrategy;
      
      protected var _ruleId:Number;
      
      public function AQGTabFrameBase(param1:*, param2:String)
      {
         super(param1,param2);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         regClickFunc("btnPopupTabFrameWinRule",this.onPopupTabFrameWinRule);
      }
      
      protected function onPopupTabFrameWinRule() : void
      {
         new RuleDialog(this._ruleId).show(AlignType.MIDDLE_CENTER,CompactDomain.currentDomain);
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         regClickFunc("btnGetWay",this.onClickGetWay);
      }
      
      protected function setRule(param1:Number) : *
      {
         setVisible("btnPopupTabFrameWinRule",!isNaN(param1));
         this._ruleId = param1;
         return this;
      }
      
      override protected function removeListeners() : void
      {
         super.removeListeners();
         this._subPanelStrategy = null;
      }
      
      protected function setTitle(param1:String) : *
      {
         return this;
      }
      
      protected function setIcon(param1:String, param2:String) : *
      {
         return this;
      }
      
      protected function showGetWay(param1:Boolean = true) : *
      {
         setVisible("btnGetWay",param1);
         return this;
      }
      
      protected function setTabConfig(param1:Array, param2:Object = null) : *
      {
         addStrategy(this._subPanelStrategy = new AQGSubPanelStrategy(param1,CompactDomain.currentDomain,param2));
         return this;
      }
      
      protected function onClickGetWay() : void
      {
      }
      
      public function changePageByKey(param1:Number) : Boolean
      {
         if(Boolean(this._subPanelStrategy))
         {
            return this._subPanelStrategy.changePageByKey(param1);
         }
         return false;
      }
      
      public function getSelectConfigIndex() : Number
      {
         return this._subPanelStrategy.getSelectConfigIndex();
      }
   }
}

