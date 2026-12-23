// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): a scene's own setup and leaving (onJoinRoom, onInitedRoom, onLeaveRoom) that throws, because a later service it calls is not ready, is told to the page and the scene opens or closes without that part; a scene whose 2014 picture was put back walks on that picture's areas (mmo.revival.WalkAreas2014), not on the later file's walk mask.
package mmo.play.scene
{
   import flash.display.BitmapData;
   import mmo.revival.WalkAreas2014;
   import flash.utils.getQualifiedClassName;
   import mmo.revival.Trace;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.command.SceneCommand;
   import mmo.play.scene.command.loadscene.scenerender.SceneOpenCommand;
   import mmo.play.scene.command.loadscene.scenerender.TaskSceneInitedCommand;
   import mmo.play.scene.helper.abstractscene.AbstractSceneHelper;
   import mmo.play.scene.helper.abstractscene.IAbstractSceneHelper;
   import mmo.play.scene.helper.cache.AutomaticCacheChecker;
   import mmo.play.scene.pathfinder.PathFinder;
   import mmo.play.scene.scrollstrategy.IScrollStrategy;
   import mmo.play.scene.scrollstrategy.ScrollStrategys;
   import mmo.util.command.SceneCommandEvent;
   
   public class AbstractScene
   {
      
      protected var _res:Sprite;
      
      private var _mapArray:Vector.<Vector.<int>>;
      
      private var _background:Sprite;
      
      private var _container:Sprite;
      
      private var _foreground:Sprite;
      
      private var _topground:Sprite;
      
      private var _obstruction:Sprite;
      
      private var _walkAreas:Vector.<DisplayObject>;
      
      private var _notWalkAreas:Vector.<DisplayObject>;
      
      private var _focusedObject:DisplayObject;
      
      private var _configHelper:IAbstractSceneHelper;
      
      private var scrollStrategy:IScrollStrategy;
      
      private var _commandsMap:Object = {};
      
      private var _needValidateLeave:Boolean = true;
      
      public function AbstractScene()
      {
         super();
      }
      
      public function get res() : Sprite
      {
         return this._res;
      }
      
      final public function setRes(param1:Sprite) : void
      {
         this._res = param1;
         this._configHelper = this.getAbstractSceneHelper();
         this._background = this.getBackground();
         this._container = this.getContainer();
         this._foreground = this.getForeground();
         this._topground = this.getTopground();
         this.cacheSceneLayers();
         this._container.mouseEnabled = false;
         this._foreground.mouseEnabled = false;
         this._topground.mouseEnabled = false;
         this._obstruction = this.getObstruction();
         this._container.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.finishSetSceneRes();
      }
      
      protected function finishSetSceneRes() : void
      {
      }
      
      final public function get abstractSceneHelper() : IAbstractSceneHelper
      {
         return this._configHelper;
      }
      
      final public function getGridSize() : int
      {
         return this._configHelper.getGridSize();
      }
      
      final public function getSceneWidth() : int
      {
         return this._configHelper.getSceneWidth();
      }
      
      final public function getSceneHeight() : int
      {
         return this._configHelper.getSceneHeight();
      }
      
      final public function get backGround() : Sprite
      {
         return this._background;
      }
      
      final public function get background() : Sprite
      {
         return this._background;
      }
      
      final public function switchBackground(param1:Sprite) : void
      {
         LayerManager.getBaseScene().removeChild(this.backGround);
         this._background = param1;
         this.cacheLayer(this._background);
         var _loc2_:int = int(LayerManager.getBaseScene().getChildIndex(this.container));
         LayerManager.getBaseScene().addChildAt(this.backGround,_loc2_);
      }
      
      final public function get container() : Sprite
      {
         return this._container;
      }
      
      final public function get foreGround() : Sprite
      {
         return this._foreground;
      }
      
      final public function get foreground() : Sprite
      {
         return this._foreground;
      }
      
      final public function get topGround() : Sprite
      {
         return this._topground;
      }
      
      final public function get topground() : Sprite
      {
         return this._topground;
      }
      
      final public function get obStruction() : Sprite
      {
         return this._obstruction;
      }
      
      final public function get obstruction() : Sprite
      {
         return this._obstruction;
      }
      
      public function onCustomCommand(param1:Object) : void
      {
      }
      
      final public function handleJoinRoom() : void
      {
         this.initRoom();
         try
         {
            this.onJoinRoom();
         }
         catch(e:Error)
         {
            Trace.log("onJoinRoom of " + getQualifiedClassName(this) + " threw: " + e.message);
         }
      }
      
      final public function handleInited() : void
      {
         try
         {
            this.onInitedRoom();
         }
         catch(e:Error)
         {
            Trace.log("onInitedRoom of " + getQualifiedClassName(this) + " threw: " + e.message);
         }
      }
      
      final public function handleDispose() : void
      {
         try
         {
            this.onLeaveRoom();
         }
         catch(e:Error)
         {
            Trace.log("onLeaveRoom of " + getQualifiedClassName(this) + " threw: " + e.message);
         }
         this.disposeRoom();
      }
      
      final public function getMapArray() : Vector.<Vector.<int>>
      {
         return this._mapArray;
      }
      
      final public function setMapArray(param1:Vector.<DisplayObject> = null, param2:Vector.<DisplayObject> = null) : void
      {
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:Boolean = false;
         var _loc15_:int = 0;
         var _loc16_:DisplayObject = null;
         if(param1 != null)
         {
            this._notWalkAreas = this._notWalkAreas.concat(param1);
         }
         if(param2 != null)
         {
            this._walkAreas = this._walkAreas.concat(param2);
         }
         var _loc3_:int = this._configHelper.getSceneWidth() / this.getGridSize() ^ 0;
         var _loc4_:int = this._configHelper.getSceneHeight() / this.getGridSize() ^ 0;
         var _loc5_:int = this._configHelper.getGridSize();
         var _loc6_:int = this._configHelper.getGridSize() * 0.5;
         var _loc7_:int = int(this._notWalkAreas.length);
         var _loc8_:int = int(this._walkAreas.length);
         var _loc9_:BitmapData = new BitmapData(this._configHelper.getSceneWidth(),this._configHelper.getSceneHeight(),true,0);
         _loc9_.draw(this.obStruction,null,null,null,new Rectangle(0,0,this._configHelper.getSceneWidth(),this._configHelper.getSceneHeight()));
         WalkAreas2014.apply(this,_loc9_);
         this._mapArray = new Vector.<Vector.<int>>(_loc3_,true);
         var _loc10_:int = 0;
         while(_loc10_ < _loc3_)
         {
            this._mapArray[_loc10_] = new Vector.<int>(_loc4_,true);
            _loc11_ = 0;
            while(_loc11_ < _loc4_)
            {
               _loc12_ = _loc10_ * _loc5_ + _loc6_;
               _loc13_ = _loc11_ * _loc5_ + _loc6_;
               _loc14_ = false;
               _loc15_ = 0;
               while(_loc15_ < _loc8_)
               {
                  _loc16_ = this._walkAreas[_loc15_];
                  if(_loc16_.hitTestPoint(_loc12_,_loc13_,true))
                  {
                     _loc14_ = true;
                     break;
                  }
                  _loc15_++;
               }
               if(_loc14_)
               {
                  this._mapArray[_loc10_][_loc11_] = 0;
               }
               else
               {
                  _loc14_ = true;
                  _loc15_ = 0;
                  while(_loc15_ < _loc7_)
                  {
                     _loc16_ = this._notWalkAreas[_loc15_];
                     if(_loc16_.hitTestPoint(_loc12_,_loc13_,true))
                     {
                        _loc14_ = false;
                        break;
                     }
                     _loc15_++;
                  }
                  if(!_loc14_)
                  {
                     this._mapArray[_loc10_][_loc11_] = 1;
                  }
                  else if(_loc9_.getPixel(_loc12_,_loc13_) != 0)
                  {
                     this._mapArray[_loc10_][_loc11_] = 1;
                  }
                  else
                  {
                     this._mapArray[_loc10_][_loc11_] = 0;
                  }
               }
               _loc11_++;
            }
            _loc10_++;
         }
         PathFinder.instance.setMap(this._mapArray,this._configHelper.getGridSize());
      }
      
      final public function removeWalkAres() : void
      {
         this._walkAreas = new Vector.<DisplayObject>();
         this._notWalkAreas = new Vector.<DisplayObject>();
      }
      
      public function setFocusedObject(param1:DisplayObject) : void
      {
         this.scrollStrategy.setFocusedObject(param1);
      }
      
      public function arridable(param1:Number, param2:Number) : Boolean
      {
         return true;
      }
      
      public function localPointToScene(param1:Point) : Point
      {
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         if(this.scrollRect != null)
         {
            _loc2_ = this.scrollRect.x;
            _loc3_ = this.scrollRect.y;
         }
         var _loc4_:Number = (param1.x + _loc2_ - this.container.x) * this.container.scaleX;
         var _loc5_:Number = (param1.y + _loc3_ - this.container.y) * this.container.scaleY;
         return new Point(_loc4_,_loc5_);
      }
      
      public function scenePointToStage(param1:Point) : Point
      {
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         if(this.scrollRect != null)
         {
            _loc2_ = this.scrollRect.x;
            _loc3_ = this.scrollRect.y;
         }
         var _loc4_:Number = param1.x / this.container.scaleX + this.container.x - _loc2_;
         var _loc5_:Number = param1.y / this.container.scaleY + this.container.y - _loc3_;
         return new Point(_loc4_,_loc5_);
      }
      
      public function get scrollRect() : Rectangle
      {
         return this._container.scrollRect;
      }
      
      public function set scrollRect(param1:Rectangle) : void
      {
         if(this._background != null)
         {
            this._background.scrollRect = param1;
         }
         if(this._container != null)
         {
            this._container.scrollRect = param1;
         }
         if(this._foreground != null)
         {
            this._foreground.scrollRect = param1;
         }
      }
      
      public function addCommand(param1:*, param2:int = 0) : void
      {
         var _loc3_:SceneCommand = this._commandsMap[param2] as SceneCommand;
         if(_loc3_ == null)
         {
            _loc3_ = new SceneCommand();
            this._commandsMap[param2] = _loc3_;
         }
         _loc3_.addCommand(param1);
      }
      
      public function executeCommands(param1:int, param2:Object, param3:Function, param4:* = null) : void
      {
         var step:int = param1;
         var content:Object = param2;
         var callback:Function = param3;
         var thisObject:* = param4;
         var cmdContainer:SceneCommand = this._commandsMap[step] as SceneCommand;
         if(cmdContainer == null)
         {
            callback.apply(thisObject,[true]);
            return;
         }
         cmdContainer.addEventListener(SceneCommandEvent.SUCCEED,function(param1:SceneCommandEvent):void
         {
            callback.apply(thisObject,[true]);
         });
         cmdContainer.addEventListener(SceneCommandEvent.FAILED,function(param1:SceneCommandEvent):void
         {
            callback.apply(thisObject,[false]);
         });
         cmdContainer.execute(content);
      }
      
      public function set needValidateLeave(param1:Boolean) : *
      {
         this._needValidateLeave = param1;
      }
      
      public function get needValidateLeave() : Boolean
      {
         return this._needValidateLeave;
      }
      
      protected function cacheSceneLayers() : void
      {
         this.cacheLayer(this._background);
         this.cacheLayer(this._container);
         this.cacheLayer(this._foreground);
         this.cacheLayer(this._topground);
      }
      
      protected function cacheLayer(param1:DisplayObjectContainer) : *
      {
         AutomaticCacheChecker.getInstance().check(param1,0);
      }
      
      protected function getAbstractSceneHelper() : IAbstractSceneHelper
      {
         return AbstractSceneHelper.getInstance();
      }
      
      protected function getDefaultLocationName() : String
      {
         throw new Error("AbstractScene::getDefaultLocationName() is implemented as virtual method");
      }
      
      public function getDefaultLocation() : Point
      {
         throw new Error("AbstractScene::getDefaultLocation() is implemented as virtual method");
      }
      
      protected function getBackground() : Sprite
      {
         throw new Error("AbstractScene::getBackGround() is implemented as virtual method");
      }
      
      protected function getForeground() : Sprite
      {
         throw new Error("AbstractScene::getForeground() is implemented as virtual method");
      }
      
      protected function getContainer() : Sprite
      {
         throw new Error("AbstractScene::getContainer() is implemented as virtual method");
      }
      
      protected function getTopground() : Sprite
      {
         throw new Error("AbstractScene::getTopground() is implemented as virtual method");
      }
      
      protected function getObstruction() : Sprite
      {
         throw new Error("AbstractScene::getObstruction() is implemented as virtual method");
      }
      
      protected function onJoinRoom() : void
      {
         throw new Error("AbstractScene::onJoinRoom() is implemented as virtual method");
      }
      
      protected function onInitedRoom() : void
      {
      }
      
      public function executeSceneCommand() : void
      {
         var _loc1_:SceneCommand = new SceneCommand();
         _loc1_.addCommand(SceneOpenCommand);
         _loc1_.addCommand(TaskSceneInitedCommand);
         _loc1_.execute({"SceneInfo":SceneManager.getInstance().loadedSceneInfo});
      }
      
      protected function onLeaveRoom() : void
      {
         throw new Error("AbstractScene::dispose() is implemented as virtual method");
      }
      
      protected function getFocusedObject() : DisplayObject
      {
         return null;
      }
      
      protected function initRoom() : void
      {
         this.removeWalkAres();
         this.setMapArray();
      }
      
      protected function disposeRoom() : void
      {
         this._mapArray = null;
         this._commandsMap = null;
         if(this.scrollStrategy != null)
         {
            this.scrollStrategy.dispose();
         }
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this._container.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         if(this._configHelper.isScrolledMap())
         {
            this.scrollStrategy = ScrollStrategys.getTrackCameraStrategy();
            this.scrollStrategy.register(this,this._focusedObject);
            this.scrollStrategy.activeStrategy();
         }
      }
   }
}

