// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import flash.display.MovieClip;
   import mmo.loader.LoaderContainer;
   
   public class ShowMoneyStrategy implements IShowStrategy
   {
      
      private var onClose:Function;
      
      public function ShowMoneyStrategy()
      {
         super();
      }
      
      public function show(param1:MovieClip, param2:Function) : void
      {
         this.onClose = param2;
         param1.mouseEnabled = false;
         param1.x = 320;
         param1.y = 173;
         LoaderContainer.instance.stage.addChild(param1);
      }
   }
}

