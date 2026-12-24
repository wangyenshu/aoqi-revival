// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the decompiler wrote a computed key of an object literal as ActionScript does not allow.
package mmo.common.aoqi.component.tab
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.play.dialog.InteractUtil;
   import mmo.util.component.tabhost.*;
   
   public class NewTabHost extends EventDispatcher
   {
      
      private var _res:*;
      
      private var _tabsNum:int;
      
      private var _selectedHandler:Function;
      
      private var _selectedChecker:Function;
      
      private var _selected:int = -1;
      
      protected var _setRes:ISetResPacker;
      
      private var _clickHelper:ClickHelper;
      
      public var onClickMcCheck:Function = null;
      
      public function NewTabHost(param1:*, param2:int, param3:int = 0, param4:Function = null, param5:Function = null)
      {
         super();
         this._res = param1;
         this._tabsNum = param2;
         this._selectedHandler = param4;
         this._selectedChecker = param5;
         if(param1 is Sprite)
         {
            this._setRes = new SetResPacker(this._res);
         }
         else
         {
            this._setRes = new SetGResPacker(this._res);
         }
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.setStateButtonEnbale(false);
         this.parseClickMap();
         this.setSelected(param3);
      }
      
      private function parseClickMap() : void
      {
         var _loc1_:Object = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._clickHelper,_loc1_,this._setRes);
      }
      
      protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         map["~_N~btnTab"] = function(param1:String):*
         {
            var _loc2_:int = int(param1.substr(3));
            setSelectedP(_loc2_,true);
         };
         map["~_N~mcCheck"] = function(param1:String):*
         {
            var _loc2_:int = int(param1.substr(3));
            InteractUtil.applyCallback(onClickMcCheck,[_loc2_]);
         };
      }
      
      public function getClickHelper() : ClickHelper
      {
         return this._clickHelper;
      }
      
      public function setSelected(param1:int, param2:Boolean = false) : void
      {
         this.setSelectedP(param1,false,param2);
      }
      
      protected function setSelectedP(param1:int, param2:Boolean, param3:Boolean = false) : void
      {
         if(param1 < 0 || param1 >= this._tabsNum)
         {
            throw new Error("select 取值范围不对,应该是0-" + (this._tabsNum - 1) + ",现" + param1);
         }
         if(!param3 && this._selected == param1)
         {
            dispatchEvent(new TabHostEvent(TabHostEvent.ON_CLICK_SAME_TAB,null));
         }
         else
         {
            if(param2 && this._selectedChecker != null)
            {
               if(!this._selectedChecker.call(null,param1))
               {
                  if(this._selectedHandler.length == 2)
                  {
                     InteractUtil.applyCallback(this._selectedHandler,[param1,this]);
                  }
                  else
                  {
                     InteractUtil.applyCallback(this._selectedHandler,[param1]);
                  }
                  return;
               }
            }
            this.updateRes(param1,param2);
            this._selected = param1;
            if(this._selectedHandler.length == 2)
            {
               InteractUtil.applyCallback(this._selectedHandler,[this._selected,this]);
            }
            else
            {
               InteractUtil.applyCallback(this._selectedHandler,[this._selected]);
            }
            dispatchEvent(new TabHostEvent(TabHostEvent.ON_TAB_CHANGE,null));
         }
      }
      
      protected function updateRes(param1:int, param2:Boolean) : void
      {
         var _loc3_:int = 0;
         while(_loc3_ < this._tabsNum)
         {
            var _revivalTab:Object = {};
            _revivalTab["tab" + _loc3_ + "?"] = _loc3_ == param1 ? 2 : 1;
            this._setRes.setByObj(_revivalTab);
            _loc3_++;
         }
      }
      
      public function getSelected() : int
      {
         return this._selected;
      }
      
      public function setAnyThing(param1:Object) : void
      {
         this._setRes.setByObj(param1);
      }
   }
}

