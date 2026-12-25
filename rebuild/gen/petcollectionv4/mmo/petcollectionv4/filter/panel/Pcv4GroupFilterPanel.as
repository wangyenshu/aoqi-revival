// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.panel
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GList;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.helper.ActUtil;
   import mmo.common.shareobject.OnceKeyUtil;
   import mmo.petcollectionv4.filter.Pcv4FilterPack;
   import mmo.petcollectionv4.filter.checker.IBehalfChecker;
   import mmo.petcollectionv4.filter.group.IPcv4PetFilterGroup;
   import mmo.petcollectionv4.other.Pcv4Config;
   
   public class Pcv4GroupFilterPanel extends AQGPanel
   {
      
      private static const SELECT:String = "ui://petcollectionv4/petcollectionv4_filter/GroupFilterSelect";
      
      private static const GROUP:String = "ui://petcollectionv4/petcollectionv4_filter/GroupFilter";
      
      private var _index:int;
      
      private var _packs:Array;
      
      private var _callback:Function;
      
      private const COUNT_LIMIT:int = 40;
      
      private const KEY_AUTO_CLOSE_R:String = "petcollectionv4_race_filter_auto_close";
      
      private var _autoCloseSwitch:Pcv4Switch;
      
      public function Pcv4GroupFilterPanel(param1:int, param2:Array, param3:Function)
      {
         super(Pcv4Config.url("petcollectionv4_filter"),Pcv4Config.cls("GroupFilterPanel"));
         this._index = param1;
         this._packs = param2;
         this._callback = param3;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~_I~btnFilter"] = function(param1:int):void
         {
            _index = param1;
            initGroups();
         };
         map["~I_I~btnItem"] = function(param1:int, param2:int):void
         {
            var _loc3_:IBehalfChecker = getChecker(param2,param1);
            _loc3_.clickNext();
            if(_autoCloseSwitch.isSelected() && _loc3_.isSelected())
            {
               onClickClose();
            }
            else
            {
               refreshItemState(getItem(param2,param1),_loc3_);
            }
         };
         map["~I~btnGroup"] = function(param1:int):void
         {
            setSoloGroup(param1);
         };
         map["btnClearAll"] = function():void
         {
            _packs.forEach(function(param1:Pcv4FilterPack, ... rest):void
            {
               var pack:Pcv4FilterPack = param1;
               var _:Array = rest;
               pack.logics.forEach(function(param1:IPcv4PetFilterGroup, ... rest):void
               {
                  param1.clearAll();
               });
            });
            initGroups();
         };
         map["btnSwitchAutoClose"] = function():void
         {
            _autoCloseSwitch.clickNext();
            updateAutoClose();
         };
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initGroups();
         this.initAutoClose();
      }
      
      private function initGroups() : void
      {
         var list:GList = null;
         var groupSelectedList:GList = null;
         this._packs.forEach(function(param1:Pcv4FilterPack, param2:int, ... rest):void
         {
            setFrame("spFilter_" + param2,_index == param2 ? 2 : 1);
         });
         setFrame("spRange",this._index + 1);
         list = getChildEx("listFusion");
         list.removeChildren();
         if(this.getCurrentPack().countItems() > this.COUNT_LIMIT)
         {
            groupSelectedList = list.addItem(SELECT).asCom.getChild("list").asList;
            groupSelectedList.removeChildren();
            this.getCurrentPack().logics.forEach(function(param1:IPcv4PetFilterGroup, param2:int, ... rest):void
            {
               var _loc4_:GButton = groupSelectedList.addItem().asButton;
               _loc4_.name = "btnGroup_" + param2;
               setText([_loc4_,"txtName"],param1.name);
            });
            groupSelectedList.resizeToFit();
            this.setG(list.addItem().asCom,this.getCurrentPack().logics[0],0);
            groupSelectedList.selectedIndex = 0;
         }
         else
         {
            this.getCurrentPack().logics.forEach(function(param1:IPcv4PetFilterGroup, param2:int, ... rest):void
            {
               setG(list.addItem().asCom,param1,param2);
            });
         }
         list.resizeToFit();
      }
      
      private function setSoloGroup(param1:int) : void
      {
         var _loc2_:GList = getChildEx("listFusion");
         var _loc3_:GComponent = _loc2_.getChildAt(1).asCom;
         this.setG(_loc3_,this.getCurrentPack().logics[param1],param1);
         getChildEx("listFusion").asList.resizeToFit();
      }
      
      private function setG(param1:GComponent, param2:IPcv4PetFilterGroup, param3:int) : void
      {
         var checkersList:GList = null;
         var com:GComponent = param1;
         var group:IPcv4PetFilterGroup = param2;
         var index:int = param3;
         com.name = "group_" + index;
         checkersList = getChildEx([com,"gList"]);
         checkersList.removeChildren(1);
         setText([checkersList.getChildAt(0).asCom,"txtTitle"],group.name);
         group.getCheckers().forEach(function(param1:IBehalfChecker, param2:int, ... rest):void
         {
            addEachChecker(checkersList,param1,param2);
         });
         checkersList.resizeToFit();
      }
      
      protected function addEachChecker(param1:GList, param2:IBehalfChecker, param3:int) : void
      {
         var _loc4_:GComponent = param1.addItem().asCom;
         _loc4_.getController("icon").selectedIndex = param2.iconly ? 0 : 1;
         _loc4_.name = "btnItem_" + param3;
         setText([_loc4_,"txtName"],param2.name);
         param2.loadIcon(getChildEx([_loc4_,"spContainer"]));
         this.refreshItemState(_loc4_,param2);
      }
      
      protected function refreshItemState(param1:GComponent, param2:IBehalfChecker) : void
      {
         setFrame(param1,param2.selectedIndex + 1);
      }
      
      private function getCurrentPack() : Pcv4FilterPack
      {
         return this._packs[this._index];
      }
      
      private function getItem(param1:int, param2:int) : GComponent
      {
         return getChildEx(["listFusion","group_" + param1,"gList","btnItem_" + param2]);
      }
      
      protected function getChecker(param1:int, param2:int) : IBehalfChecker
      {
         var _loc3_:IPcv4PetFilterGroup = this.getCurrentPack().logics[param1];
         return _loc3_.getCheckers()[param2];
      }
      
      private function initAutoClose() : void
      {
         this._autoCloseSwitch = new Pcv4Switch(!OnceKeyUtil.getKey(this.KEY_AUTO_CLOSE_R,false));
         this.updateAutoClose();
      }
      
      private function updateAutoClose() : void
      {
         setFrame("btnSwitchAutoClose",this._autoCloseSwitch.selectedIndex + 1);
      }
      
      override protected function onClickClose() : void
      {
         super.onClickClose();
         OnceKeyUtil.setKeyDone(this.KEY_AUTO_CLOSE_R,!this._autoCloseSwitch.isSelected());
         ActUtil.applyCallback(this._callback);
      }
   }
}

