// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.aoqi.core
{
   import com.fairygui.UIPackage;
   import flash.system.ApplicationDomain;
   import mmo.common.Loading;
   import mmo.common.dialog.common.strategy.AQGSubPanelStrategyBase;
   import mmo.common.event.EnterFrameManager;
   import mmo.loader.CompactDomain;
   import mmo.loader.FGUILoader;

   public class AQGSubPanel extends AQGComponent
   {
      protected var subDomain:CompactDomain;
      protected var parentDomain:CompactDomain;
      public function AQGSubPanel(param1:String, param2:String, param3:CompactDomain = null, param4:Boolean = false, param5:Boolean = true)
      {
         super(param1,param2,param4,param5);
      }
      public function setParentStrategy(param1:AQGSubPanelStrategyBase) : void
      {
         
      }
      public function changeHidden(param1:Boolean) : void
      {
         
      }
      public function changeParentPageByKey(param1:Number) : Boolean
      {
         return false;
      }
      public function get domain() : CompactDomain
      {
         return null;
      }
      override public function dispose() : void
      {
         
      }
   }
}
