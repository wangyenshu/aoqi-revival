// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.hittest.bumper
{
   import flash.display.DisplayObject;
   import mmo.common.GlobalVariable;
   import mmo.play.hittest.HitHandleMode;
   import mmo.play.hittest.bumphandler.IBumpHandler;
   import mmo.play.hittest.checker.IBumpChecker;
   import mmo.play.hittest.checker.RegPointChecker;
   import mmo.play.scene.clickableobj.ClickableObjManager;
   
   public class BumpBumper implements IBumper
   {
      
      private var _name:String;
      
      private var _firstContent:DisplayObject;
      
      private var _secondContent:DisplayObject;
      
      private var _handleMode:int;
      
      private var _needClick:Boolean = true;
      
      private var _checker:IBumpChecker;
      
      private var _hitCounter:int;
      
      private var _handler:IBumpHandler;
      
      private var _clickObjManager:ClickableObjManager;
      
      public function BumpBumper(param1:String, param2:DisplayObject, param3:DisplayObject, param4:IBumpHandler, param5:ClickableObjManager)
      {
         super();
         this._name = param1;
         this._firstContent = param2;
         this._secondContent = param3;
         this._handler = param4;
         this._clickObjManager = param5;
         this._hitCounter = 0;
         this._handleMode = HitHandleMode.ONCE;
         this._checker = RegPointChecker.getInstance();
      }
      
      final public function getName() : String
      {
         return this._name;
      }
      
      final public function getFirstContent() : DisplayObject
      {
         return this._firstContent;
      }
      
      final public function getSecondContent() : DisplayObject
      {
         return this._secondContent;
      }
      
      final public function setChecker(param1:IBumpChecker) : void
      {
         this._checker = param1;
      }
      
      final public function setHandleMode(param1:int) : void
      {
         this._handleMode = param1;
      }
      
      final public function setNeedClick(param1:Boolean) : void
      {
         this._needClick = param1;
      }
      
      public function checkCollision() : void
      {
         if(Boolean(GlobalVariable.instance.getVar("will_click_and_open_new_act")))
         {
            this._clickObjManager.resetControlItem();
            return;
         }
         if(this._handleMode == HitHandleMode.NONE)
         {
            return;
         }
         if(this._needClick && this._clickObjManager.curClickObject != this._firstContent)
         {
            return;
         }
         var _loc1_:Boolean = this._checker.check(this._firstContent,this._secondContent);
         if(_loc1_)
         {
            ++this._hitCounter;
         }
         else
         {
            this._hitCounter = 0;
         }
         if(this._handleMode == HitHandleMode.ALWAYS)
         {
            this._handler.handleBump();
         }
         else if(this._handleMode == HitHandleMode.ONCE && this._hitCounter == 1)
         {
            this._handler.handleBump();
         }
      }
      
      public function dispose() : void
      {
         this._firstContent = null;
         this._secondContent = null;
         this._handler.dispose();
         this._handler = null;
         this._checker = null;
      }
   }
}

