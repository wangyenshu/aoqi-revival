// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.openablepackage
{
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.openablepackage.IOpenablePackageService;
   import mmo.interfaces.material.openablepackage.OpenablePackage;
   import mmo.interfaces.material.openablepackage.OpenablePackageItem;
   import mmo.play.globalfunctions.forSvc;
   
   public class OpenablePackagePreview extends AQGPanel
   {
      
      private static const ITEM_PER_PAGE:int = 12;
      
      private var _materialSvc:IMaterialService = forSvc(IMaterialService);
      
      private var _openablePackageSvc:IOpenablePackageService = forSvc(IOpenablePackageService);
      
      private var _openablePackage:OpenablePackage;
      
      private var _pageComponentStrategy:PageComponentStrategy;
      
      public function OpenablePackagePreview(param1:OpenablePackage)
      {
         super("openablepackage/openablepackage_res","PackagePreview");
         this._openablePackage = param1;
      }
      
      override protected function initComponents() : void
      {
         var data:Array = null;
         super.initComponents();
         setText(["txtPackageName"],this._openablePackage.name);
         setFrame(["mcTips"],this._openablePackage.isRandomItemPackage ? 2 : 1);
         data = [];
         this._openablePackage.packageItems.forEach(function(param1:OpenablePackageItem, ... rest):void
         {
            data.push(param1);
         });
         this._pageComponentStrategy = new PageComponentStrategy(data,this.onPageChange,ITEM_PER_PAGE);
         addStrategy(this._pageComponentStrategy);
      }
      
      private function onPageChange(param1:Array) : void
      {
         this.updatePanel();
      }
      
      private function updatePanel() : void
      {
         var _loc3_:OpenablePackageItem = null;
         var _loc1_:Array = this._pageComponentStrategy.getCurrentPageData();
         var _loc2_:int = 0;
         while(_loc2_ < ITEM_PER_PAGE)
         {
            if(_loc2_ < _loc1_.length)
            {
               setVisible(["spItem_" + _loc2_],true);
               _loc3_ = _loc1_[_loc2_];
               UnifiedIconLoader.setIcon(getChildEx(["spItem_" + _loc2_,"spIcon"]),_loc3_.materialParams,60);
               if(this._openablePackage.isRandomItemPackage)
               {
                  setVisible(["spItem_" + _loc2_,"spRate"],true);
                  setText(["spItem_" + _loc2_,"spRate","txtNum"],_loc3_.rate * 100 + "%");
               }
               else
               {
                  setVisible(["spItem_" + _loc2_,"spRate"],false);
               }
            }
            else
            {
               setVisible(["spItem_" + _loc2_],false);
            }
            _loc2_++;
         }
      }
   }
}

