// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): an exit of a scene to a place of later years (a door of the 2024 scene file to a scene the 2014 configuration does not know: the 超级 islands of 梦之岛 …) is left shut instead of leading to a scene that cannot load.
package mmo.play.scene
{
   import flash.display.DisplayObject;
   import mmo.revival.Trace;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.play.action.ActionHelper;
   import mmo.play.depth.DepthManager;
   import mmo.play.hittest.HitManager;
   import mmo.play.hittest.bumper.BumpBumper;
   import mmo.play.hittest.bumper.IBumper;
   import mmo.play.hittest.bumphandler.IBumpHandler;
   import mmo.play.hittest.bumphandler.SceneEntranceHandler;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.PlayerManagerEvent;
   import mmo.play.player.movable.IMovable;
   import mmo.play.scene.clickableobj.ClickableObjManager;
   import mmo.play.scene.helper.player.DefaultPlayerGenerator;
   import mmo.play.scene.helper.player.IPlayerGenerator;
   import mmo.play.scene.initsceneobject.InitSceneObject;
   import mmo.play.scene.pathfinder.PathFinder;
   import mmo.util.constants.EventListenerPriority;
   
   public class SceneBase extends AbstractScene
   {
      
      private static const PLAYER_BORN_RANGE:int = 32;
      
      protected var _isNeedInitSceneObject:Boolean = false;
      
      protected var _initSceneObject:InitSceneObject;
      
      private var _defaultLocation:Point;
      
      private var _initPoints:Object;
      
      private var _clickObjManager:ClickableObjManager;
      
      protected var _hitManager:HitManager;
      
      private var _depthManager:DepthManager;
      
      private var _actionHelper:ActionHelper;
      
      private var _hasInitRoom:Boolean = false;
      
      protected var _needSuspend:Boolean = true;
      
      public function SceneBase(param1:int = 0, param2:int = 0, param3:int = 0, param4:int = 0, param5:Array = null)
      {
         var _loc6_:Array = null;
         super();
         if(param5 != null && param5.length > 0)
         {
            _loc6_ = param5[int(param5.length * Math.random())];
            param1 = int(_loc6_[0]);
            param2 = int(_loc6_[1]);
            param3 = _loc6_.length > 2 ? int(_loc6_[2]) : 0;
            param4 = _loc6_.length > 3 ? int(_loc6_[3]) : 0;
         }
         if(param3 > 0)
         {
            param1 += Math.round(param4 * Math.random());
         }
         if(param4 > 0)
         {
            param2 += Math.round(param4 * Math.random());
         }
         this._defaultLocation = new Point(param1,param2);
         this._initPoints = {};
         this.addInitLocation(this.getDefaultLocationName(),this.getDefaultLocation());
      }
      
      public function getPlayerGenerator() : IPlayerGenerator
      {
         return new DefaultPlayerGenerator();
      }
      
      public function get actionHelper() : ActionHelper
      {
         return this._actionHelper;
      }
      
      public function get depthManager() : DepthManager
      {
         return this._depthManager;
      }
      
      public function get needSuspend() : Boolean
      {
         return this._needSuspend;
      }
      
      protected function addEntrances(param1:DisplayObject, param2:String, param3:String = "default", param4:DisplayObject = null, param5:Function = null) : void
      {
         var _loc7_:String = ConfigReader.instance.getSceneDescription(param2);
         if(_loc7_ == null && param5 == null)
         {
            Trace.log("scene: an exit to " + param2 + ", a place the 2014 configuration does not know, is left shut");
            return;
         }
         var _loc6_:IBumpHandler = new SceneEntranceHandler(param2,param3,param5);
         this._addEntranceHandler(_loc6_,param1,param4);
         if(_loc7_ != null)
         {
            if(param4 != null)
            {
               TipsManager.getInstance().addTips(param4 as InteractiveObject,_loc7_);
            }
            else if(param1 != null)
            {
               TipsManager.getInstance().addTips(param1 as InteractiveObject,_loc7_);
            }
         }
      }
      
      protected function _addEntranceHandler(param1:IBumpHandler, param2:DisplayObject, param3:DisplayObject) : void
      {
         var _loc4_:Sprite = null;
         if(param3 != null)
         {
            _loc4_ = param3 as Sprite;
         }
         else
         {
            _loc4_ = param2 as Sprite;
         }
         if(Boolean(_loc4_))
         {
            _loc4_.buttonMode = true;
         }
         this.addHitObjectWithBumpHandler(param1,param2,param3);
      }
      
      protected function addHitObjectWithBumpHandler(param1:IBumpHandler, param2:DisplayObject, param3:DisplayObject = null) : void
      {
         if(PlayerManager.getInstance().myPlayer == null)
         {
            throw new Error("addEntrance()必须在构造完成后调用，onJoinRoom()中或之后调用");
         }
         var _loc4_:Sprite = PlayerManager.getInstance().myPlayer;
         var _loc5_:IBumper = new BumpBumper("SE_" + param2.name,param2,_loc4_,param1,this._clickObjManager);
         this._hitManager.addBumper(_loc5_);
         if(param3 != null)
         {
            param2.visible = false;
            this.addWalkTarget(param3,param2);
         }
         else
         {
            param2.visible = true;
            param2.alpha = 0;
            this.addWalkTarget(param2,param2);
         }
      }
      
      protected function addWalkTarget(param1:DisplayObject, param2:DisplayObject = null) : void
      {
         if(param2 == null)
         {
            param2 = param1;
         }
         this._clickObjManager.addClickableObj(param1,param2);
      }
      
      protected function addInitLocation(param1:String, param2:Point) : void
      {
         this._initPoints[param1] = param2;
      }
      
      override protected function getDefaultLocationName() : String
      {
         return "default";
      }
      
      override public function getDefaultLocation() : Point
      {
         return this._defaultLocation;
      }
      
      public function getChildByName(param1:String) : DisplayObject
      {
         return this._res.getChildByName(param1);
      }
      
      override protected function getBackground() : Sprite
      {
         return this.getChildByName("background") as Sprite;
      }
      
      override protected function getForeground() : Sprite
      {
         return this.getChildByName("foreground") as Sprite;
      }
      
      override protected function getContainer() : Sprite
      {
         return this.getChildByName("overlap") as Sprite;
      }
      
      override protected function getObstruction() : Sprite
      {
         return this.getChildByName("obstruction") as Sprite;
      }
      
      override protected function getTopground() : Sprite
      {
         return this.getChildByName("topground") as Sprite;
      }
      
      override protected function onJoinRoom() : void
      {
      }
      
      override protected function onLeaveRoom() : void
      {
      }
      
      protected function onUserEnterRoom(param1:PlayerManagerEvent) : void
      {
         if(!this._hasInitRoom)
         {
            this.container.addChild(param1.player);
         }
         else
         {
            this._depthManager.addChild(param1.player);
         }
      }
      
      protected function onUserLeaveRoom(param1:PlayerManagerEvent) : void
      {
         DisplayUtil.stopAndRemove(param1.player);
      }
      
      final override protected function initRoom() : void
      {
         super.initRoom();
         this.initPlayerManager();
         this._depthManager = new DepthManager(this.container);
         this._hitManager = new HitManager();
         this._clickObjManager = new ClickableObjManager();
         this._clickObjManager.setControlItem(PlayerManager.getInstance().myPlayer as IMovable);
         this._actionHelper = new ActionHelper();
         this.showEffectes();
         this._hasInitRoom = true;
         this._initSceneObject = new InitSceneObject(container);
         if(this._isNeedInitSceneObject)
         {
            this._initSceneObject.initSceneObject();
         }
      }
      
      final override protected function disposeRoom() : void
      {
         if(this._hitManager != null)
         {
            this._hitManager.dispose();
            this._hitManager = null;
         }
         if(this._clickObjManager != null)
         {
            this._clickObjManager.dispose();
            this._clickObjManager = null;
         }
         if(this._depthManager != null)
         {
            this._depthManager.dispose();
            this._depthManager = null;
         }
         if(this._actionHelper != null)
         {
            this._actionHelper.dispose();
            this._actionHelper = null;
         }
         PlayerManager.getInstance().removeEventListener(PlayerManagerEvent.ENTER_ROOM,this.onUserEnterRoom);
         PlayerManager.getInstance().removeEventListener(PlayerManagerEvent.LEAVE_ROOM,this.onUserLeaveRoom);
         PlayerManager.getInstance().clearPlayers();
         this.clearEffectes();
         this._initSceneObject.disposeSceneObject();
         super.disposeRoom();
      }
      
      protected function showEffectes() : void
      {
      }
      
      protected function clearEffectes() : void
      {
      }
      
      private function initPlayerManager() : void
      {
         PlayerManager.getInstance().addEventListener(PlayerManagerEvent.ENTER_ROOM,this.onUserEnterRoom,false,EventListenerPriority.FIVE,true);
         PlayerManager.getInstance().addEventListener(PlayerManagerEvent.LEAVE_ROOM,this.onUserLeaveRoom,false,0,true);
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.locationName;
         var _loc2_:Point = this._initPoints[_loc1_];
         if(_loc2_ == null)
         {
            _loc2_ = this._initPoints["default"];
         }
         _loc2_.x += Math.random() * PLAYER_BORN_RANGE - (PLAYER_BORN_RANGE >> 1);
         _loc2_.y += Math.random() * PLAYER_BORN_RANGE - (PLAYER_BORN_RANGE >> 1);
         _loc2_ = PathFinder.instance.searchnearpoint(_loc2_.x,_loc2_.y);
         PlayerManager.getInstance().initPlayers(this,_loc2_);
      }
      
      override public function arridable(param1:Number, param2:Number) : Boolean
      {
         return PathFinder.instance.validatePointIsInUnMovableArea(new Point(param1,param2));
      }
      
      protected function getSceneDomain() : ApplicationDomain
      {
         return SceneManager.getInstance().loadedSceneInfo.applicationDomain;
      }
   }
}

