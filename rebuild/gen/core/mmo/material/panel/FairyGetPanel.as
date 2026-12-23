// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.NoViewStrategy;
   
   public class FairyGetPanel extends MaterialPanelBase
   {
      
      private var _waitMovie:MovieClip;
      
      public function FairyGetPanel()
      {
         super(new NoViewStrategy(),new DefaultShowStrategy());
      }
      
      override public function showPanel(param1:MaterialPanelData, param2:Function) : void
      {
         super.showPanel(param1,param2);
      }
      
      override protected function initPanel() : void
      {
         var container:Sprite = null;
         var mcFairy:Sprite = content["fairy"];
         container = mcFairy["container"];
         var waitMovieClass:Class = getDefinitionByName("mmo.common.LoadingMovie") as Class;
         this._waitMovie = MovieClip(new waitMovieClass());
         container.addChild(this._waitMovie);
         LoadResUtil.getResInDomian("fairyicon/fairyicon" + data.mid,"mmo.fairy.sicon" + data.mid,function(param1:MovieClip):void
         {
            DisplayUtil.clearContainer(container);
            container.addChild(param1);
         },ApplicationDomain.currentDomain);
      }
   }
}

