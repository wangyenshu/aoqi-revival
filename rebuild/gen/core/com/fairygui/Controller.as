// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.action.ControllerAction;
   import com.fairygui.action.PlayTransitionAction;
   import com.fairygui.event.StateChangeEvent;
   import flash.events.EventDispatcher;
   
   [Event(name="stateChanged",type="com.fairygui.event.StateChangeEvent")]
   public class Controller extends EventDispatcher
   {
      
      private static var _nextPageId:uint;
      
      private var _name:String;
      
      private var _selectedIndex:int;
      
      private var _previousIndex:int;
      
      private var _pageIds:Array;
      
      private var _pageNames:Array;
      
      private var _actions:Vector.<ControllerAction>;
      
      internal var _parent:GComponent;
      
      internal var _autoRadioGroupDepth:Boolean;
      
      public var changing:Boolean;
      
      public function Controller()
      {
         super();
         this._pageIds = [];
         this._pageNames = [];
         this._selectedIndex = -1;
         this._previousIndex = -1;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function set name(param1:String) : void
      {
         this._name = param1;
      }
      
      public function get parent() : GComponent
      {
         return this._parent;
      }
      
      public function get selectedIndex() : int
      {
         return this._selectedIndex;
      }
      
      public function set selectedIndex(param1:int) : void
      {
         if(this._selectedIndex != param1)
         {
            if(param1 > this._pageIds.length - 1)
            {
               throw new Error("index out of bounds: " + param1);
            }
            this.changing = true;
            this._previousIndex = this._selectedIndex;
            this._selectedIndex = param1;
            this._parent.applyController(this);
            this.dispatchEvent(new StateChangeEvent(StateChangeEvent.CHANGED));
            this.changing = false;
         }
      }
      
      public function setSelectedIndex(param1:int) : void
      {
         if(this._selectedIndex != param1)
         {
            if(param1 > this._pageIds.length - 1)
            {
               throw new Error("index out of bounds: " + param1);
            }
            this.changing = true;
            this._previousIndex = this._selectedIndex;
            this._selectedIndex = param1;
            this._parent.applyController(this);
            this.changing = false;
         }
      }
      
      public function get previsousIndex() : int
      {
         return this._previousIndex;
      }
      
      public function get selectedPage() : String
      {
         if(this._selectedIndex == -1)
         {
            return null;
         }
         return this._pageNames[this._selectedIndex];
      }
      
      public function set selectedPage(param1:String) : void
      {
         var _loc2_:int = this._pageNames.indexOf(param1);
         if(_loc2_ == -1)
         {
            _loc2_ = 0;
         }
         this.selectedIndex = _loc2_;
      }
      
      public function setSelectedPage(param1:String) : void
      {
         var _loc2_:int = this._pageNames.indexOf(param1);
         if(_loc2_ == -1)
         {
            _loc2_ = 0;
         }
         this.setSelectedIndex(_loc2_);
      }
      
      public function get previousPage() : String
      {
         if(this._previousIndex == -1)
         {
            return null;
         }
         return this._pageNames[this._previousIndex];
      }
      
      public function get pageCount() : int
      {
         return this._pageIds.length;
      }
      
      public function getPageName(param1:int) : String
      {
         return this._pageNames[param1];
      }
      
      public function addPage(param1:String = "") : void
      {
         this.addPageAt(param1,this._pageIds.length);
      }
      
      public function addPageAt(param1:String, param2:int) : void
      {
         var _loc3_:String = "_" + _nextPageId++;
         if(param2 == this._pageIds.length)
         {
            this._pageIds.push(_loc3_);
            this._pageNames.push(param1);
         }
         else
         {
            this._pageIds.splice(param2,0,_loc3_);
            this._pageNames.splice(param2,0,param1);
         }
      }
      
      public function removePage(param1:String) : void
      {
         var _loc2_:int = this._pageNames.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._pageIds.splice(_loc2_,1);
            this._pageNames.splice(_loc2_,1);
            if(this._selectedIndex >= this._pageIds.length)
            {
               this.selectedIndex = this._selectedIndex - 1;
            }
            else
            {
               this._parent.applyController(this);
            }
         }
      }
      
      public function removePageAt(param1:int) : void
      {
         this._pageIds.splice(param1,1);
         this._pageNames.splice(param1,1);
         if(this._selectedIndex >= this._pageIds.length)
         {
            this.selectedIndex = this._selectedIndex - 1;
         }
         else
         {
            this._parent.applyController(this);
         }
      }
      
      public function clearPages() : void
      {
         this._pageIds.length = 0;
         this._pageNames.length = 0;
         if(this._selectedIndex != -1)
         {
            this.selectedIndex = -1;
         }
         else
         {
            this._parent.applyController(this);
         }
      }
      
      public function hasPage(param1:String) : Boolean
      {
         return this._pageNames.indexOf(param1) != -1;
      }
      
      public function getPageIndexById(param1:String) : int
      {
         return this._pageIds.indexOf(param1);
      }
      
      public function getPageIdByName(param1:String) : String
      {
         var _loc2_:int = this._pageNames.indexOf(param1);
         if(_loc2_ != -1)
         {
            return this._pageIds[_loc2_];
         }
         return null;
      }
      
      public function getPageNameById(param1:String) : String
      {
         var _loc2_:int = this._pageIds.indexOf(param1);
         if(_loc2_ != -1)
         {
            return this._pageNames[_loc2_];
         }
         return null;
      }
      
      public function getPageId(param1:int) : String
      {
         return this._pageIds[param1];
      }
      
      public function get selectedPageId() : String
      {
         if(this._selectedIndex == -1)
         {
            return null;
         }
         return this._pageIds[this._selectedIndex];
      }
      
      public function set selectedPageId(param1:String) : void
      {
         var _loc2_:int = this._pageIds.indexOf(param1);
         this.selectedIndex = _loc2_;
      }
      
      public function set oppositePageId(param1:String) : void
      {
         var _loc2_:int = this._pageIds.indexOf(param1);
         if(_loc2_ > 0)
         {
            this.selectedIndex = 0;
         }
         else if(this._pageIds.length > 1)
         {
            this.selectedIndex = 1;
         }
      }
      
      public function get previousPageId() : String
      {
         if(this._previousIndex == -1)
         {
            return null;
         }
         return this._pageIds[this._previousIndex];
      }
      
      public function runActions() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(Boolean(this._actions))
         {
            _loc1_ = int(this._actions.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               this._actions[_loc2_].run(this,this.previousPageId,this.selectedPageId);
               _loc2_++;
            }
         }
      }
      
      public function setup(param1:XML) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:XML = null;
         var _loc15_:ControllerAction = null;
         var _loc16_:int = 0;
         var _loc17_:PlayTransitionAction = null;
         this._name = param1.@name;
         this._autoRadioGroupDepth = param1.@autoRadioGroupDepth == "true";
         var _loc2_:String = param1.@homePageType;
         var _loc5_:int = 0;
         if(Boolean(_loc2_))
         {
            _loc3_ = param1.@homePage;
            _loc5_ = -1;
            if(_loc2_ == "branch")
            {
               _loc4_ = UIPackage.branch;
            }
            else if(_loc2_ == "variable")
            {
               _loc4_ = UIPackage.getVar(_loc3_);
            }
         }
         var _loc8_:String = param1.@pages;
         if(Boolean(_loc8_))
         {
            _loc10_ = _loc8_.split(",");
            _loc11_ = int(_loc10_.length);
            _loc6_ = 0;
            while(_loc6_ < _loc11_)
            {
               _loc12_ = _loc10_[_loc6_];
               _loc13_ = _loc10_[_loc6_ + 1];
               if(_loc5_ == -1 && (_loc4_ == null ? Boolean(_loc12_ == _loc3_) : Boolean(_loc13_ == _loc4_)))
               {
                  _loc5_ = int(this._pageIds.length);
               }
               this._pageIds.push(_loc12_);
               this._pageNames.push(_loc13_);
               _loc6_ += 2;
            }
         }
         var _loc9_:XMLList = param1.action;
         if(_loc9_.length() > 0)
         {
            this._actions = new Vector.<ControllerAction>();
            for each(_loc14_ in _loc9_)
            {
               _loc15_ = ControllerAction.createAction(_loc14_.@type);
               _loc15_.setup(_loc14_);
               this._actions.push(_loc15_);
            }
         }
         _loc8_ = param1.@transitions;
         if(Boolean(_loc8_))
         {
            if(!this._actions)
            {
               this._actions = new Vector.<ControllerAction>();
            }
            _loc10_ = _loc8_.split(",");
            _loc11_ = int(_loc10_.length);
            _loc6_ = 0;
            while(_loc6_ < _loc11_)
            {
               _loc8_ = _loc10_[_loc6_];
               if(_loc8_)
               {
                  _loc17_ = new PlayTransitionAction();
                  _loc7_ = _loc8_.indexOf("=");
                  _loc17_.transitionName = _loc8_.substr(_loc7_ + 1);
                  _loc8_ = _loc8_.substring(0,_loc7_);
                  _loc7_ = _loc8_.indexOf("-");
                  _loc16_ = parseInt(_loc8_.substring(_loc7_ + 1));
                  if(_loc16_ < this._pageIds.length)
                  {
                     _loc17_.toPage = [this._pageIds[_loc16_]];
                  }
                  _loc8_ = _loc8_.substring(0,_loc7_);
                  if(_loc8_ != "*")
                  {
                     _loc16_ = parseInt(_loc8_);
                     if(_loc16_ < this._pageIds.length)
                     {
                        _loc17_.fromPage = [this._pageIds[_loc16_]];
                     }
                  }
                  _loc17_.stopOnExit = true;
                  this._actions.push(_loc17_);
               }
               _loc6_++;
            }
         }
         if(Boolean(this._parent) && this._pageIds.length > 0)
         {
            this._selectedIndex = _loc5_ < 0 ? 0 : _loc5_;
         }
         else
         {
            this._selectedIndex = -1;
         }
      }
   }
}

