// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.greensock.TweenLite;
   import flash.display.MovieClip;
   import flash.events.Event;
   import mmo.common.AlignType;
   import mmo.common.EventBinder;
   import mmo.common.ProgressFullSprite;
   import mmo.common.compatible.CompactEvent;
   import mmo.common.component.ComplexMovie;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.shareobject.OnceKeyUtil;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.entity.IBattle;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.battle.service.BattleParams;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.loader.SpineLoader;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.globalfunctions.optValue;
   
   public class InnerActPartMovie
   {
      
      public function InnerActPartMovie()
      {
         super();
      }
      
      private static function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void
      {
         var _loc4_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc4_.lockScreen(param1,param2,param3);
      }
      
      private static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      private static function get interactHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      public static function playBattle(param1:Object, param2:Function, param3:Array) : void
      {
         var battle:IBattle = null;
         var type:String = null;
         var onBattleDispose:Function = null;
         var respData:Object = param1;
         var callBack:Function = param2;
         var arrayParams:Array = param3;
         onBattleDispose = function(param1:BattleEvent):void
         {
            battle.removeEventListener(type,onBattleDispose);
            if(callBack.length <= 0)
            {
               callBack.apply();
            }
            else
            {
               arrayParams = arrayParams.concat();
               arrayParams.unshift(battle);
               callBack.apply(null,arrayParams);
            }
         };
         var battleSvc:IBattleService = ServiceContainer.getService(IBattleService);
         var objBattleResult:Object = respData;
         if(respData.hasOwnProperty("br"))
         {
            objBattleResult = respData["br"];
         }
         battle = battleSvc.playBattleResult(objBattleResult);
         type = BattleEvent.ON_BATTLE_DISPOSE;
         battle.addEventListener(type,onBattleDispose);
      }
      
      public static function playBattleWithParams(param1:Object, param2:Function, param3:BattleParams = null, param4:Object = null, param5:Boolean = false) : void
      {
         var battle:IBattle = null;
         var type:String = null;
         var onBattleDispose:Function = null;
         var key:String = null;
         var respData:Object = param1;
         var callBack:Function = param2;
         var battleParams:BattleParams = param3;
         var objSkipParams:Object = param4;
         var onlyFlow:Boolean = param5;
         onBattleDispose = function(param1:BattleEvent):void
         {
            var evt:BattleEvent = param1;
            battle.removeEventListener(type,onBattleDispose);
            battle = null;
            InnerActPartMovie.lockScreen(true);
            TweenLite.delayedCall(0.3,function():*
            {
               InnerActPartMovie.lockScreen(false);
               InnerActPartMovie.applyCallback(callBack);
            });
         };
         var battleSvc:IBattleService = ServiceContainer.getService(IBattleService);
         var objBattleResult:Object = respData;
         if(respData.hasOwnProperty("br"))
         {
            objBattleResult = respData["br"];
         }
         if(onlyFlow)
         {
            battle = battleSvc.playBattleFlow(objBattleResult,battleParams);
         }
         else
         {
            battle = battleSvc.playBattleResult(objBattleResult,battleParams);
         }
         if(battle == null)
         {
            InnerActPartMovie.applyCallback(callBack);
            return;
         }
         type = BattleEvent.ON_BATTLE_DISPOSE;
         battle.addEventListener(type,onBattleDispose);
         if(objSkipParams != null)
         {
            for(key in objSkipParams)
            {
               battle.setSkipBattleFlowParams(key,objSkipParams[key]);
            }
         }
      }
      
      public static function playSpineMovieOnContainer(param1:GComponent, param2:*, param3:String, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Number = 0, param8:Number = 0, param9:Number = 1, param10:Boolean = true, param11:Object = null) : void
      {
         var container:GComponent = param1;
         var spineUrl:* = param2;
         var spineCls:String = param3;
         var callback:Function = param4;
         var isLoop:Boolean = param5;
         var isLock:Boolean = param6;
         var pX:Number = param7;
         var pY:Number = param8;
         var scale:Number = param9;
         var useTwoColor:Boolean = param10;
         var extra:Object = param11;
         if(spineUrl is ComplexMovie)
         {
            playSpineMovie(container,spineUrl,spineCls,callback,isLoop,isLock,pX,pY,scale,useTwoColor,extra);
         }
         else
         {
            if(isLock)
            {
               InnerActPartMovie.lockScreen(true);
            }
            Loader.load(spineUrl,function():*
            {
               if(isLock)
               {
                  InnerActPartMovie.lockScreen(false);
               }
               var _loc1_:ComplexMovie = new ComplexMovie(spineUrl);
               if(Boolean(extra) && extra.hasOwnProperty("onLoaded"))
               {
                  InnerActPartMovie.applyCallback(extra["onLoaded"],[_loc1_]);
               }
               playSpineMovie(container,_loc1_,spineCls,callback,isLoop,isLock,pX,pY,scale,useTwoColor,extra);
            },null,Loader.SPINE,SceneDomain.instance.getActMovieDomain());
         }
      }
      
      public static function playSpineMovie(param1:GComponent, param2:ComplexMovie, param3:String, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Number = 0, param8:Number = 0, param9:Number = 1, param10:Boolean = true, param11:Object = null) : void
      {
         var container:GComponent = param1;
         var spineMovie:ComplexMovie = param2;
         var spineCls:String = param3;
         var callback:Function = param4;
         var isLoop:Boolean = param5;
         var isLock:Boolean = param6;
         var pX:Number = param7;
         var pY:Number = param8;
         var scale:Number = param9;
         var useTwoColor:Boolean = param10;
         var extra:Object = param11;
         if(isLock)
         {
            InnerActPartMovie.lockScreen(true);
         }
         spineMovie.setUseTwoColor(useTwoColor);
         spineMovie.play(spineCls,isLoop);
         spineMovie.setXY(pX,pY);
         spineMovie.scaleX = spineMovie.scaleY = scale;
         if(container == null)
         {
            ModalDialogManager.getInstance().addModalDialogWithChangLayer(spineMovie,AlignType.NONE,PanelEffect.NONE,true,pX,pY);
         }
         else
         {
            container.addChild(spineMovie);
         }
         if(Boolean(extra) && extra.hasOwnProperty("onShowed"))
         {
            InnerActPartMovie.applyCallback(extra["onShowed"],[spineMovie]);
         }
         if(!isLoop)
         {
            spineMovie.onceEnd(function():*
            {
               if(container == null)
               {
                  ModalDialogManager.getInstance().removeModalDialog(spineMovie);
               }
               spineMovie.removeFromParent();
               spineMovie.stop();
               spineMovie.dispose();
               spineMovie = null;
               if(isLock)
               {
                  InnerActPartMovie.lockScreen(false);
               }
               InnerActPartMovie.applyCallback(callback);
            });
         }
      }
      
      public static function loadAndPlay(param1:Object, param2:Function = null, param3:Boolean = false) : void
      {
         var loadAndPlayT:Function = null;
         var domain:CompactDomain = null;
         var playable:Object = param1;
         var callback:Function = param2;
         var shouldCheckOnce:Boolean = param3;
         if(shouldCheckOnce)
         {
            if(playable["key"] == null)
            {
               throw new Error("The key of playable is null.");
            }
            if(OnceKeyUtil.getKey(playable["key"]))
            {
               applyCallback(callback);
               return;
            }
         }
         if(playable["type"] == "movie")
         {
            loadAndPlayT = InnerActPartMovie.interactHelper.loadPlayMovie;
         }
         else
         {
            if(playable["type"] == "movieS")
            {
               (function():*
               {
                  var url:* = undefined;
                  var pKey:* = new Namespace("");
                  url = ComplexMovie.fixSpineUrl(playable["url"]);
                  pKey = "SpineLoader_ActUtil";
                  ProgressFullSprite.show(false,pKey);
                  SpineLoader.load(url).then(function():*
                  {
                     var removeFunc:*;
                     var cm:* = undefined;
                     ProgressFullSprite.close(pKey);
                     cm = new ComplexMovie(url);
                     removeFunc = InnerActPartMovie.addWindowMiddleCenter(cm);
                     cm.scaleX = optValue(playable,"scale",1);
                     cm.scaleY = optValue(playable,"scale",1);
                     cm.play(playable["cls"],false);
                     cm.onceEnd(function():*
                     {
                        removeFunc();
                        cm.dispose();
                        SpineLoader.clear(url);
                        applyCallback(callback);
                     });
                  });
               })();
               return;
            }
            if(playable["type"] == "movieP")
            {
               if(!playable.hasOwnProperty("raceId"))
               {
                  throw new Error("The field \'raceId\' is require.");
               }
               domain = new CompactDomain();
               ActMovieHelper.loadAndPlayPetStartMovWithUrl(playable["raceId"],playable["url"],playable["cls"],function():*
               {
                  domain.release();
                  applyCallback(callback);
               },domain);
               return;
            }
            if(playable["type"] != "comic")
            {
               throw Error("playable type define error.");
            }
            loadAndPlayT = (forSvc(ITaskHelper) as ITaskHelper).load_PlayComic;
         }
         loadAndPlayT(playable["url"],playable["cls"],callback);
      }
      
      public static function addWindowMiddleCenter(param1:*, param2:Number = 0, param3:Number = 0) : Function
      {
         var window:* = param1;
         var xOffset:Number = param2;
         var yOffset:Number = param3;
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(window,AlignType.NONE,PanelEffect.NONE,true,LoaderContainer.stageWidth / 2 + xOffset,LoaderContainer.stageHeight / 2 + yOffset);
         return function():*
         {
            ModalDialogManager.getInstance().removeModalDialog(window,PanelEffect.NONE);
         };
      }
      
      public static function playCommonMov(param1:String, param2:String, param3:Function = null, param4:Number = 0, param5:Number = 0) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var callback:Function = param3;
         var x:Number = param4;
         var y:Number = param5;
         LoadResUtil.getResInDomian(url,cls,function(param1:MovieClip):*
         {
            InnerActPartMovie.interactHelper.playMovie(param1,callback,true,x,y,false);
         },SceneDomain.instance.getActMovieDomain().app());
      }
      
      public static function playMovieClip(param1:MovieClip, param2:Function = null, param3:int = -1, param4:Boolean = true) : void
      {
         var mc:MovieClip = param1;
         var callback:Function = param2;
         var endFrame:int = param3;
         var needLock:Boolean = param4;
         if(mc == null)
         {
            InnerActPartMovie.applyCallback(callback);
         }
         if(needLock)
         {
            InnerActPartMovie.lockScreen(true);
         }
         if(endFrame < 0)
         {
            endFrame = mc.totalFrames - 1;
         }
         mc.addFrameScript(endFrame,function():void
         {
            mc.addFrameScript(endFrame,null);
            mc.visible = false;
            mc.gotoAndStop(1);
            if(needLock)
            {
               InnerActPartMovie.lockScreen(false);
            }
            InnerActPartMovie.applyCallback(callback);
         });
         mc.visible = true;
         mc.gotoAndPlay(1);
      }
      
      public static function playFlickerMovie(param1:GComponent, param2:int, param3:Function, param4:Object = null) : void
      {
         var binder:EventBinder = null;
         var moviesAll:Vector.<GMovieClip> = null;
         var movies:Vector.<GMovieClip> = null;
         var reverse:Boolean = false;
         var finalIndexes:Array = null;
         var ctrlState:Object = null;
         var endCall:Function = null;
         var mvWrapper:GComponent = param1;
         var finalIndex:int = param2;
         var callback:Function = param3;
         var vars:Object = param4;
         var findMovieItems:Function = function(param1:GComponent):Vector.<GMovieClip>
         {
            var _loc2_:Vector.<GMovieClip> = new Vector.<GMovieClip>();
            var _loc3_:int = 0;
            while(_loc3_ < param1.numChildren)
            {
               if(param1.getChild("item" + _loc3_) == null)
               {
                  break;
               }
               _loc2_.push(param1.getChild("item" + _loc3_) as GMovieClip);
               _loc3_++;
            }
            return _loc2_;
         };
         var stopAndHideAll:Function = function(param1:Vector.<GMovieClip>):void
         {
            var _loc2_:int = 0;
            while(_loc2_ < param1.length)
            {
               param1[_loc2_].playing = false;
               param1[_loc2_].visible = false;
               _loc2_++;
            }
         };
         var stopAndHideFilter:Function = function(param1:Vector.<GMovieClip>, param2:Array):void
         {
            var _loc3_:int = 0;
            while(_loc3_ < param1.length)
            {
               if(param2.length == 0 || param2.indexOf(_loc3_) == -1)
               {
                  param1[_loc3_].playing = false;
                  param1[_loc3_].visible = false;
               }
               _loc3_++;
            }
         };
         var filterMovies:Function = function(param1:Vector.<GMovieClip>, param2:Object):Vector.<GMovieClip>
         {
            var _loc3_:Array = optValue(param2,"indexes",null);
            if(_loc3_ == null)
            {
               return param1;
            }
            var _loc4_:Vector.<GMovieClip> = new Vector.<GMovieClip>(_loc3_.length);
            var _loc5_:int = 0;
            while(_loc5_ < _loc3_.length)
            {
               _loc4_[_loc5_] = param1[_loc3_[_loc5_]];
               _loc5_++;
            }
            return _loc4_;
         };
         var playMovie:Function = function(param1:GMovieClip, param2:Object, param3:Function):void
         {
            var movieT:GMovieClip = param1;
            var varsT:Object = param2;
            var callbackT:Function = param3;
            movieT.visible = true;
            movieT.playing = true;
            movieT.setPlaySettings(0,-1,optValue(varsT,"finalFlickerTimes",1),-1,function():*
            {
               movieT.visible = false;
               movieT.playing = false;
               callbackT();
            });
         };
         var playMovies:Function = function(param1:Vector.<GMovieClip>, param2:Object, param3:Function):void
         {
            var _loc4_:Array = [param1.length];
            var _loc5_:Function = createCounterCallback(param1.length,param3);
            var _loc6_:int = 0;
            while(_loc6_ < param1.length)
            {
               playMovie(param1[_loc6_],param2,_loc5_);
               _loc6_++;
            }
         };
         binder = new EventBinder();
         moviesAll = findMovieItems(mvWrapper);
         movies = filterMovies(moviesAll,vars);
         reverse = Boolean(optValue(vars,"reverse",false));
         finalIndexes = optValue(vars,"finalIndexes",[]);
         ctrlState = {
            "restRound":optValue(vars,"round",3),
            "index":optValue(vars,"beginIndex",0),
            "enterFrameCounter":0,
            "enterFrameDelay":1,
            "enterFrameSync":optValue(vars,"enterFrameSync",false),
            "enterFrameReturn":false,
            "roundZeroReturn":optValue(vars,"roundZeroReturn",false),
            "roundZeroFlicker":optValue(vars,"roundZeroFlicker",false)
         };
         InnerActPartMovie.lockScreen(true);
         mvWrapper.visible = true;
         endCall = function():*
         {
            mvWrapper.visible = false;
            InnerActPartMovie.lockScreen(false);
            callback();
         };
         binder.bind(mvWrapper,CompactEvent.ENTER_FRAME,function(param1:Event):*
         {
            var movie:GMovieClip;
            var evt:Event = param1;
            if(Boolean(ctrlState["enterFrameReturn"]))
            {
               return;
            }
            movie = movies[ctrlState["index"]];
            if(ctrlState["restRound"] <= 0)
            {
               if(Boolean(ctrlState["roundZeroReturn"]))
               {
                  stopAndHideFilter(moviesAll,finalIndexes);
                  binder.unBindAll();
                  endCall();
                  return;
               }
               if(Boolean(ctrlState["roundZeroFlicker"]))
               {
                  stopAndHideFilter(moviesAll,finalIndexes);
                  binder.unBindAll();
                  playMovies(movies,vars,endCall);
                  return;
               }
               if(moviesAll.indexOf(movie) == finalIndex)
               {
                  stopAndHideFilter(moviesAll,finalIndexes);
                  binder.unBindAll();
                  playMovie(movie,vars,endCall);
                  return;
               }
            }
            if(ctrlState["restRound"] <= 0 && ctrlState["index"] !== 0)
            {
               stopAndHideFilter(moviesAll,finalIndexes);
            }
            else
            {
               stopAndHideAll(moviesAll);
            }
            movie.visible = true;
            movie.playing = true;
            if(Boolean(ctrlState["enterFrameSync"]))
            {
               ctrlState["enterFrameReturn"] = true;
               movie.playing = true;
               movie.setPlaySettings(0,-1,1,-1,function():*
               {
                  ctrlState["enterFrameReturn"] = false;
                  ctrlState["index"] += reverse ? -1 : 1;
                  if(reverse && ctrlState["index"] < 0)
                  {
                     ctrlState["index"] = movies.length - 1;
                  }
                  if(!reverse && ctrlState["index"] >= movies.length || reverse && ctrlState["index"] == 1)
                  {
                     if(!reverse)
                     {
                        ctrlState["index"] = 0;
                     }
                     ctrlState["restRound"] -= 1;
                  }
               });
               return;
            }
            movie.frame = 0;
            ctrlState["enterFrameCounter"] += 1;
            if(ctrlState["enterFrameCounter"] >= ctrlState["enterFrameDelay"])
            {
               ctrlState["enterFrameCounter"] = 0;
               ctrlState["index"] += reverse ? -1 : 1;
               if(reverse && ctrlState["index"] < 0)
               {
                  ctrlState["index"] = movies.length - 1;
               }
               if(!reverse && ctrlState["index"] >= movies.length || reverse && ctrlState["index"] == 1)
               {
                  if(!reverse)
                  {
                     ctrlState["index"] = 0;
                  }
                  ctrlState["restRound"] -= 1;
                  ctrlState["enterFrameDelay"] += 1;
               }
            }
         });
      }
      
      public static function createCounterCallback(param1:int, param2:Function) : Function
      {
         var counter:Array = null;
         var num:int = param1;
         var resolve:Function = param2;
         counter = [num];
         return function():*
         {
            counter[0] -= 1;
            if(counter[0] <= 0)
            {
               resolve();
            }
         };
      }
   }
}

