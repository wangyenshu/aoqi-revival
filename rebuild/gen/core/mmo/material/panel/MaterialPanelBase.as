// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.system.ApplicationDomain;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.material.panel.strategy.IGetViewStrategy;
   import mmo.material.panel.strategy.IShowStrategy;
   
   public class MaterialPanelBase
   {
      
      protected var data:MaterialPanelData;
      
      protected var content:MovieClip;
      
      protected var onClose:Function;
      
      protected var getViewStrategy:IGetViewStrategy;
      
      protected var showStrategy:IShowStrategy;
      
      public function MaterialPanelBase(param1:IGetViewStrategy, param2:IShowStrategy)
      {
         super();
         this.getViewStrategy = param1;
         this.showStrategy = param2;
      }
      
      public function showPanel(param1:MaterialPanelData, param2:Function) : void
      {
         this.data = param1;
         this.onClose = param2;
         this.getViewStrategy.getView(param1,this.onGetView);
      }
      
      private function onGetView() : void
      {
         this.getPanel();
      }
      
      private function getPanel() : void
      {
         var cl:Class = null;
         var resourceConfig:Object = this.getPanelResourceConfig();
         var className:String = resourceConfig.c;
         if(ApplicationDomain.currentDomain.hasDefinition(className))
         {
            cl = ApplicationDomain.currentDomain.getDefinition(className) as Class;
            this.onGetPanel(new cl() as MovieClip);
         }
         else
         {
            ResScheduler.getResource(resourceConfig.f,function(param1:MovieClip):*
            {
               onGetPanel(param1);
            },className);
         }
      }
      
      protected function getPanelResourceConfig() : Object
      {
         return MaterialPanelData.type_class_map[this.data.panelType];
      }
      
      private function onGetPanel(param1:MovieClip) : void
      {
         this.content = param1;
         this.content.name = "MaterialGetPanel";
         param1.addEventListener(PanelEvent.REMOVED,this.onRemovedTipsOrPanel);
         this.initPanel();
         this.showStrategy.show(param1,this.onClose);
      }
      
      protected function initPanel() : void
      {
         throw new Error("need override");
      }
      
      private function onRemovedTipsOrPanel(param1:PanelEvent) : void
      {
         param1.target.removeEventListener(PanelEvent.REMOVED,this.onRemovedTipsOrPanel);
         this.onClose(false);
      }
   }
}

