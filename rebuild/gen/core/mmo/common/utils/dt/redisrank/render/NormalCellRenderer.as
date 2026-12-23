// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.redisrank.render
{
   import com.fairygui.GComponent;
   import flash.events.Event;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   
   public class NormalCellRenderer implements IRankCellRenderer
   {
      
      private var _res:*;
      
      protected var _setResPacker:ISetResPacker;
      
      protected var _clickHelper:ClickHelper;
      
      protected var _data:Object;
      
      public function NormalCellRenderer(param1:*)
      {
         super();
         this._res = param1;
         if(param1 is GComponent)
         {
            this._setResPacker = new SetGResPacker(this._res);
         }
         else
         {
            this._setResPacker = new SetResPacker(this._res);
         }
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.setStateButtonEnbale(false);
         this.initListener();
      }
      
      protected function initListener() : void
      {
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
         this.parseClickMap();
      }
      
      private function parseClickMap() : void
      {
         var _loc1_:Object = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._clickHelper,_loc1_,this._setResPacker);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      private function onRemoveFromStage(param1:Event) : void
      {
         this.dispose();
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         if(this.checkIsDataEmpty())
         {
            this.setWhenDataEmpty();
         }
         else
         {
            this.setWhenDataNotEmpty();
         }
      }
      
      protected function setWhenDataEmpty() : void
      {
         this._setResPacker.setVisible("",false);
      }
      
      protected function setWhenDataNotEmpty() : void
      {
         this._setResPacker.setVisible("",true);
      }
      
      protected function checkIsDataEmpty() : Boolean
      {
         return this._data == null;
      }
      
      public function dispose() : void
      {
         this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
         this._clickHelper.dispose();
      }
   }
}

