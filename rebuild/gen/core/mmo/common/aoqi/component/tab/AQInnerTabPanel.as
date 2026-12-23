// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.core.AQPanelSafe;
   
   public class AQInnerTabPanel extends AQPanelSafe
   {
      
      public function AQInnerTabPanel(param1:String, param2:String)
      {
         super(param1,param2);
      }
      
      override protected function setComponents(param1:uint = 0) : void
      {
         super.setComponents(AQPanel.OPT_SET_MATERIAL_TIPS | param1);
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

