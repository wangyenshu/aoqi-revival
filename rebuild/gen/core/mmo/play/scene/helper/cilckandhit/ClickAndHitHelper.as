// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.cilckandhit
{
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.shoot.IShootService;
   import mmo.loader.LoaderContainer;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class ClickAndHitHelper
   {
      
      private static var _instance:ClickAndHitHelper;
      
      private var targets:Dictionary;
      
      private var currentClickTarget:HitTarget;
      
      private var hasCapture:Boolean;
      
      public function ClickAndHitHelper()
      {
         super();
         this.targets = new Dictionary();
         this.getStage.addEventListener(Event.ENTER_FRAME,this.onFrame);
         this.getStage.addEventListener(MouseEvent.CLICK,this.onClickStage,true);
      }
      
      public static function get instance() : ClickAndHitHelper
      {
         if(_instance == null)
         {
            _instance = new ClickAndHitHelper();
         }
         return _instance;
      }
      
      private static function calcDistance2(param1:Number, param2:Number, param3:Number, param4:Number) : Number
      {
         return (param1 - param3) * (param1 - param3) + (param2 - param4) * (param2 - param4);
      }
      
      private function get getStage() : Stage
      {
         return LoaderContainer.instance.stage;
      }
      
      public function registerTarget(param1:InteractiveObject, param2:Boolean = false, param3:int = 100, param4:Boolean = true) : Boolean
      {
         if(param1 == null)
         {
            throw new Error("ClickAndHitHelper: register obj is null");
         }
         var _loc5_:HitTarget = new HitTarget(param1,param2,param3);
         param1.addEventListener(MouseEvent.CLICK,this.onClickTarget,true);
         param1.addEventListener(MouseEvent.CLICK,this.onClickTargetAfter);
         this.targets[param1] = _loc5_;
         if(param4)
         {
            param1.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemove);
         }
         return true;
      }
      
      public function remove(param1:InteractiveObject) : void
      {
         this.targets[param1] = null;
         delete this.targets[param1];
      }
      
      private function onRemove(param1:Event) : void
      {
         this.remove(param1.currentTarget as InteractiveObject);
      }
      
      private function onClickStage(param1:MouseEvent) : void
      {
         this.currentClickTarget = null;
         this.hasCapture = false;
      }
      
      private function onClickTarget(param1:MouseEvent) : void
      {
         var _loc5_:IMovable = null;
         var _loc6_:Point = null;
         var _loc7_:Object = null;
         this.hasCapture = true;
         var _loc2_:IShootService = ServiceContainer.getService(IShootService) as IShootService;
         if(_loc2_.isReady)
         {
            return;
         }
         var _loc3_:InteractiveObject = param1.currentTarget as InteractiveObject;
         var _loc4_:HitTarget = this.targets[_loc3_] as HitTarget;
         if(_loc4_ == null)
         {
            return;
         }
         if(_loc4_.walkToRegisterPoint)
         {
            param1.stopImmediatePropagation();
            _loc5_ = IMovable(PlayerManager.getInstance().myPlayer);
            _loc6_ = this.getTargetPoint(_loc3_);
            _loc7_ = PlayerManager.getInstance().myPlayer.moveTo(_loc6_.x,_loc6_.y);
            if(_loc7_ == null)
            {
               _loc3_.dispatchEvent(new ClickAndHitEvent(ClickAndHitEvent.ON_WALK_FAIL));
               return;
            }
         }
         this.currentClickTarget = _loc4_;
         this.getStage.addEventListener(Event.ENTER_FRAME,this.onFrame);
      }
      
      private function onClickTargetAfter(param1:MouseEvent) : void
      {
         if(!this.hasCapture)
         {
            this.onClickTarget(param1);
         }
      }
      
      private function onFrame(param1:Event) : void
      {
         var player:PlayerBase = null;
         var targetPoint:Point = null;
         var distance2:Number = NaN;
         var evt:Event = param1;
         if(this.currentClickTarget == null || this.currentClickTarget.target == null || this.currentClickTarget.target.parent == null)
         {
            this.getStage.removeEventListener(Event.ENTER_FRAME,this.onFrame);
            return;
         }
         try
         {
            player = PlayerManager.getInstance().myPlayer;
            targetPoint = this.getTargetPoint(this.currentClickTarget.target);
            distance2 = calcDistance2(player.x,player.y,targetPoint.x,targetPoint.y);
            if(distance2 <= this.currentClickTarget.distance2)
            {
               this.currentClickTarget.target.dispatchEvent(new ClickAndHitEvent(ClickAndHitEvent.ON_CLICK_AND_HIT));
               this.currentClickTarget = null;
               this.getStage.removeEventListener(Event.ENTER_FRAME,this.onFrame);
            }
         }
         catch(e:Error)
         {
            getStage.removeEventListener(Event.ENTER_FRAME,onFrame);
         }
      }
      
      private function getTargetPoint(param1:InteractiveObject) : Point
      {
         var _loc2_:Point = new Point(param1.x,param1.y);
         var _loc3_:DisplayObjectContainer = param1.parent;
         var _loc4_:SceneBase = SceneManager.getInstance().loadedSceneInfo.scene;
         if(_loc3_ != _loc4_.res)
         {
            _loc2_ = _loc3_.localToGlobal(_loc2_);
            _loc2_ = _loc4_.localPointToScene(_loc2_);
         }
         return _loc2_;
      }
   }
}

