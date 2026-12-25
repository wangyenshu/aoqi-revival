// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GComponent;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   
   public class Pcv4ResWrap
   {
      
      private var _res:SetGResPacker;
      
      private var _clickHelper:ClickHelper;
      
      public function Pcv4ResWrap(param1:GComponent)
      {
         super();
         this._res = new SetGResPacker(param1);
         this._clickHelper = new ClickHelper(param1);
      }
      
      protected function get res() : ISetResPacker
      {
         return this._res;
      }
      
      protected function initComponents() : void
      {
         this.setVisible(false);
         this.initClickHelper();
      }
      
      private function initClickHelper() : void
      {
         var _loc1_:* = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._clickHelper,_loc1_,this._res);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      public function setVisible(param1:Boolean) : void
      {
         this._res.setVisible("",param1);
      }
      
      public function dispose() : void
      {
         if(Boolean(this._clickHelper))
         {
            this._clickHelper.dispose();
            this._clickHelper = null;
         }
         this._res = null;
      }
   }
}

