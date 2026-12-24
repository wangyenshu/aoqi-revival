// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.action
{
   import com.fairygui.Controller;
   
   public class ControllerAction
   {
      
      public var fromPage:Array;
      
      public var toPage:Array;
      
      public function ControllerAction()
      {
         super();
      }
      
      public static function createAction(param1:String) : ControllerAction
      {
         switch(param1)
         {
            case "play_transition":
               return new PlayTransitionAction();
            case "change_page":
               return new ChangePageAction();
            default:
               return null;
         }
      }
      
      public function run(param1:Controller, param2:String, param3:String) : void
      {
         if((this.fromPage == null || this.fromPage.length == 0 || this.fromPage.indexOf(param2) != -1) && (this.toPage == null || this.toPage.length == 0 || this.toPage.indexOf(param3) != -1))
         {
            this.enter(param1);
         }
         else
         {
            this.leave(param1);
         }
      }
      
      protected function enter(param1:Controller) : void
      {
      }
      
      protected function leave(param1:Controller) : void
      {
      }
      
      public function setup(param1:XML) : void
      {
         var _loc2_:String = null;
         _loc2_ = param1.@fromPage;
         if(Boolean(_loc2_))
         {
            this.fromPage = _loc2_.split(",");
         }
         _loc2_ = param1.@toPage;
         if(Boolean(_loc2_))
         {
            this.toPage = _loc2_.split(",");
         }
      }
   }
}

