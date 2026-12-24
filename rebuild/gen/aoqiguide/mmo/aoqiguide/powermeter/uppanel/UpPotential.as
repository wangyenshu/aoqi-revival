// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter.uppanel
{
   import flash.display.MovieClip;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.dialog.InteractUtil;
   
   public class UpPotential extends InteractDialogBase
   {
      
      public function UpPotential()
      {
         super("aoqiguide/uppanel/uppotential_res","mmo.aoqiguide.UpPotential",true);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         InteractUtil.regArrowBtns(_res);
         InteractUtil.regServiceClick(_res);
      }
   }
}

