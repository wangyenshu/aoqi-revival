// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import flash.display.MovieClip;
   import mmo.common.AlignType;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class TipsShowStrategy implements IShowStrategy
   {
      
      public function TipsShowStrategy()
      {
         super();
      }
      
      public function show(param1:MovieClip, param2:Function) : void
      {
         ModalDialogManager.getInstance().addModalDialog(param1,AlignType.NONE,PanelEffect.NONE,false,-70,173,false);
      }
   }
}

