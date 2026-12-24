// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.action
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   
   public class ChangePageAction extends ControllerAction
   {
      
      public var objectId:String;
      
      public var controllerName:String;
      
      public var targetPage:String;
      
      public function ChangePageAction()
      {
         super();
      }
      
      override protected function enter(param1:Controller) : void
      {
         var _loc2_:GComponent = null;
         var _loc3_:Controller = null;
         if(!this.controllerName)
         {
            return;
         }
         if(Boolean(this.objectId))
         {
            _loc2_ = param1.parent.getChildById(this.objectId) as GComponent;
         }
         else
         {
            _loc2_ = param1.parent;
         }
         if(Boolean(_loc2_))
         {
            _loc3_ = _loc2_.getController(this.controllerName);
            if(Boolean(_loc3_) && Boolean(_loc3_ != param1) && !_loc3_.changing)
            {
               if(this.targetPage == "~1")
               {
                  if(param1.selectedIndex < _loc3_.pageCount)
                  {
                     _loc3_.selectedIndex = param1.selectedIndex;
                  }
               }
               else if(this.targetPage == "~2")
               {
                  _loc3_.selectedPage = param1.selectedPage;
               }
               else
               {
                  _loc3_.selectedPageId = this.targetPage;
               }
            }
         }
      }
      
      override public function setup(param1:XML) : void
      {
         super.setup(param1);
         this.objectId = param1.@objectId;
         this.controllerName = param1.@controller;
         this.targetPage = param1.@targetPage;
      }
   }
}

