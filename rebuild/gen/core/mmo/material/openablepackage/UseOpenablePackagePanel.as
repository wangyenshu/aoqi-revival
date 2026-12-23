// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.material.openablepackage
{
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.helper.ActUtil;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.openablepackage.IOpenablePackageService;
   import mmo.interfaces.material.openablepackage.OpenablePackage;
   import mmo.interfaces.material.openablepackage.OpenablePackageItem;
   import mmo.interfaces.material.openablepackage.UserOpenablePackage;
   import mmo.play.globalfunctions.forSvc;
   import mmo.util.component.numcount.NumCountEvent;
   import mmo.util.component.numcount.NumCountX;

   public class UseOpenablePackagePanel extends AQGPanel
   {
      public function UseOpenablePackagePanel(param1:UserOpenablePackage)
      {
         super("openablepackage/openablepackage_res","UseSelectPackage");
      }
      override protected function initComponents() : void
      {
         
      }
      override protected function initClickMap(param1:Object) : void
      {
         
      }
   }
}
