// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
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
      
      private var parentStrategy:AQGSubPanelStrategyBase;
      
      public function AQGSubPanel(param1:String, param2:String, param3:CompactDomain = null, param4:Boolean = false, param5:Boolean = true)
      {
         super(param1,param2,param4,param5);
         Loading.show();
         EnterFrameManager.instance.registerNextFrame(this.startInit,[param3]);
      }
      
      public function setParentStrategy(param1:AQGSubPanelStrategyBase) : void
      {
         this.parentStrategy = param1;
      }
      
      public function changeHidden(param1:Boolean) : void
      {
      }
      
      public function changeParentPageByKey(param1:Number) : Boolean
      {
         if(Boolean(this.parentStrategy))
         {
            return this.parentStrategy.selectTabByKey(param1);
         }
         return false;
      }
      
      private function startInit(param1:CompactDomain) : void
      {
         Loading.close();
         if(Boolean(this._url) && this._url.length > 0)
         {
            if(Boolean(UIPackage.getPackage(_url[0])))
            {
               onLoaded();
            }
            else
            {
               this.loadRes(param1);
            }
         }
      }
      
      public function get domain() : CompactDomain
      {
         return this.parentDomain || this.subDomain;
      }
      
      private function loadRes(param1:CompactDomain) : void
      {
         if(Boolean(this._url) && this._url.length > 0)
         {
            if(!param1)
            {
               this.subDomain = new CompactDomain(ApplicationDomain.currentDomain);
               param1 = this.subDomain;
            }
            else
            {
               this.parentDomain = param1;
            }
            Loading.show();
            FGUILoader.loadPackage(_url,this.onLoaded,param1);
         }
      }
      
      override public function dispose() : void
      {
         if(isDisposed)
         {
            return;
         }
         this.parentDomain = null;
         super.dispose();
         if(Boolean(this.subDomain))
         {
            this.subDomain = null;
         }
      }
   }
}

