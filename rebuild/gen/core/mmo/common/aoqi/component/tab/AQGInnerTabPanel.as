// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQGPanelSafe;
   
   public class AQGInnerTabPanel extends AQGPanelSafe
   {
      
      public function AQGInnerTabPanel(param1:String, param2:String)
      {
         super(param1,param2);
      }
      
      override protected function setComponents(param1:uint = 0) : void
      {
         super.setComponents(AQGPanel.OPT_SET_MATERIAL_TIPS | param1);
      }
      
      override protected function addToStage() : void
      {
         applyThen();
      }
      
      override protected function needDelayDisposeDomain() : Boolean
      {
         return true;
      }
   }
}

