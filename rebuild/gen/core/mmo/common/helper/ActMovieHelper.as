// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the live panels scale themselves from the live design size (LoaderContainer.designWidth, designHeight: 1136×640) to the stage; the 2014 loader has neither, and its stage is the design (960×560).
package mmo.common.helper
{
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.DisplayObjectContainer;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.errors.IOError;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.setTimeout;
   import mmo.common.AlignType;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class ActMovieHelper
   {
      
      public function ActMovieHelper()
      {
         super();
      }
      
      public static function addBackGroundInContainer(param1:*) : void
      {
         var _loc2_:Sprite = ActMovieHelper.getBackGround();
         if(param1 is GComponent)
         {
            (param1 as GComponent).addChild(new GObject(_loc2_));
         }
         else
         {
            (param1 as Sprite).addChild(_loc2_);
         }
      }
      
      public static function getBackGround() : Sprite
      {
         var _loc1_:Sprite = new Sprite();
         var _loc2_:Number = 0.6;
         _loc1_.graphics.beginFill(0,_loc2_);
         _loc1_.graphics.drawRect(-500,-200,2000,1200);
         _loc1_.graphics.endFill();
         return _loc1_;
      }
      
      public static function playMovieClip(param1:*, param2:int, param3:Function) : void
      {
         var mc:MovieClip = null;
         var gmc:GMovieClip = null;
         var mcOrGmc:* = param1;
         var startFrame:int = param2;
         var callback:Function = param3;
         if(mcOrGmc is MovieClip)
         {
            mc = mcOrGmc;
            mc.addFrameScript(mc.totalFrames - 1,function():void
            {
               mc.addFrameScript(mc.totalFrames - 1,null);
               mc.stop();
               callback && callback();
            });
            mc.gotoAndPlay(startFrame);
         }
         else
         {
            gmc = mcOrGmc;
            gmc.gotoAndPlay(startFrame,callback);
         }
      }
      
      public static function playLotteryMovieMutilTarget(param1:MovieClip, param2:Array, param3:Function) : void
      {
         var remains:int = 0;
         var movie:MovieClip = param1;
         var targets:Array = param2;
         var callback:Function = param3;
         var addTargetFrameScript:Function = function(param1:int, param2:int):void
         {
            var frame:int = param1;
            var target:int = param2;
            movie.addFrameScript(frame,function():void
            {
               movie.getChildByName("mcTarget_" + target).visible = true;
               --remains;
               if(remains <= 0)
               {
                  playedEnd();
               }
               movie.addFrameScript(frame,null);
            });
         };
         var playedEnd:Function = function():void
         {
            movie.stop();
            callback();
         };
         remains = 0;
         movie.gotoAndStop(1);
         targets.forEach(function(param1:int, param2:int, ... rest):void
         {
            var _loc4_:int = ActUtil.getFrameByLabel(movie,"target_" + param1);
            if(_loc4_ <= 0)
            {
               throw new Error("cant no find label target_" + param1);
            }
            var _loc5_:MovieClip = movie.getChildByName("mcTarget_" + param1) as MovieClip;
            if(_loc5_ == null)
            {
               throw new Error("cant no find mcTarget_" + param1);
            }
            ++remains;
            addTargetFrameScript(_loc4_ - 1,param1);
         });
         movie.gotoAndPlay(1);
      }
      
      public static function lateralEaseMove(param1:Object, param2:Object, param3:Function) : void
      {
         var _loc4_:Number = (param2.height - param1.height) / 2;
         easeMoveRes(param1,{
            "p0":{
               "x":-param1.width,
               "y":_loc4_
            },
            "p1":{
               "x":param2.width / 2,
               "y":_loc4_
            },
            "p2":{
               "x":param2.width + param1.width,
               "y":_loc4_
            },
            "callback":param3
         });
      }
      
      public static function easeMoveRes(param1:Object, param2:Object) : void
      {
         var startShow:Function = null;
         var startOut:Function = null;
         var res:Object = param1;
         var vars:Object = param2;
         var startIn:Function = function():void
         {
            TweenLite.to(res,0.5,{
               "x":vars["p1"]["x"],
               "y":vars["p1"]["y"],
               "alpha":vars["p1"]["alpha"],
               "ease":Linear.easeIn,
               "onComplete":startShow
            });
         };
         startShow = function():void
         {
            TweenLite.to(res,Number(vars["duration"]) || 1,{"onComplete":startOut});
         };
         startOut = function():void
         {
            TweenLite.to(res,0.5,{
               "x":vars["p2"]["x"],
               "y":vars["p2"]["y"],
               "alpha":vars["p2"]["alpha"],
               "ease":Linear.easeOut,
               "onComplete":function():void
               {
                  vars["callback"] && vars["callback"]();
                  res["x"] = vars["p0"]["x"];
                  res["y"] = vars["p0"]["y"];
               }
            });
         };
         res["x"] = vars["p0"]["x"];
         res["y"] = vars["p0"]["y"];
         res["alpha"] = vars["p0"]["alpha"];
         startIn();
      }
      
      public static function playLotteryObjs(param1:Object) : void
      {
         var setResPacker:ISetResPacker = null;
         var labelKey:String = null;
         var resultKey:String = null;
         var delays:Array = null;
         var rounds:int = 0;
         var startId:int = 0;
         var lockScreen:Boolean = false;
         var targetsNum:int = 0;
         var result:Array = null;
         var mcIdx:int = 0;
         var curIdx:int = 0;
         var preIdx:int = 0;
         var curRound:int = 0;
         var delay:int = 0;
         var params:Object = param1;
         var delayDoNextAction:Function = function():void
         {
            delay = delays[curRound - 1];
            setTimeout(function():void
            {
               var preIdxInResult:int = 0;
               preIdx = curIdx;
               ++curIdx;
               if(curIdx >= targetsNum)
               {
                  curIdx %= targetsNum;
                  ++curRound;
               }
               setResPacker.setVisible(labelKey + preIdx,false);
               if(curRound == rounds && curIdx > 0 || curRound > rounds)
               {
                  preIdxInResult = result.indexOf(startId + preIdx);
                  if(preIdxInResult != -1)
                  {
                     result.splice(preIdxInResult,1);
                     setResPacker.setVisible(resultKey + preIdx,true);
                  }
               }
               if(result.length <= 0)
               {
                  setTimeout(function():void
                  {
                     mcIdx = 0;
                     while(mcIdx < targetsNum)
                     {
                        setResPacker.setVisible(labelKey + mcIdx,false);
                        setResPacker.setVisible(resultKey + mcIdx,false);
                        ++mcIdx;
                     }
                     if(lockScreen)
                     {
                        ActUtil.taskHelper.lockScreen(false);
                     }
                     ActUtil.applyCallback(params["callback"]);
                  },delay);
               }
               else
               {
                  setResPacker.setVisible(labelKey + curIdx,true);
                  delayDoNextAction();
               }
            },delay);
         };
         if(params["container"] is GComponent)
         {
            setResPacker = new SetGResPacker(params["container"]);
         }
         else
         {
            setResPacker = new SetResPacker(params["container"]);
         }
         labelKey = getValue(params,["labelKey"],"mcTarget_");
         resultKey = getValue(params,["resultKey"],"mcTarget_");
         delays = getValue(params,["delays"],[50,100,200,400]);
         rounds = int(delays.length);
         startId = getValue(params,["startId"],0);
         lockScreen = getValue(params,["lockScreen"],true);
         targetsNum = int(params["targetsNum"]);
         result = (params["result"] as Array).concat();
         mcIdx = 0;
         while(mcIdx < targetsNum)
         {
            setResPacker.setVisible(labelKey + mcIdx,mcIdx == 0);
            setResPacker.setVisible(resultKey + mcIdx,false);
            mcIdx++;
         }
         curIdx = 0;
         curRound = 1;
         if(lockScreen)
         {
            ActUtil.taskHelper.lockScreen(true);
         }
         delayDoNextAction();
      }
      
      public static function getValue(param1:Object, param2:Array, param3:* = null) : *
      {
         var _loc4_:String = null;
         if(param1 != null)
         {
            for each(_loc4_ in param2)
            {
               if(param1.hasOwnProperty(_loc4_))
               {
                  return param1[_loc4_];
               }
            }
         }
         return param3;
      }
      
      public static function loadAndPlayMov(param1:String, param2:String, param3:Function = null, param4:Boolean = false, param5:String = "") : void
      {
         var _loc6_:Object = {};
         _loc6_["url"] = param1;
         _loc6_["cls"] = param2;
         if(param5 != "")
         {
            _loc6_["key"] = param5;
         }
         _loc6_["type"] = "movie";
         ActUtil.loadAndPlay(_loc6_,param3,param4);
      }
      
      public static function loadAndPlaySpineMov(param1:String, param2:String, param3:Function = null, param4:Boolean = false) : void
      {
         var _loc5_:Object = {};
         _loc5_["url"] = param1;
         _loc5_["cls"] = param2;
         _loc5_["type"] = "movieS";
         ActUtil.loadAndPlay(_loc5_,param3,param4);
      }
      
      public static function loadAndPlayMovToFrame(param1:String, param2:String, param3:*, param4:Function = null, param5:Boolean = true) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var frame:* = param3;
         var callback:Function = param4;
         var isRemoveAuto:Boolean = param5;
         ProgressFullSprite.show();
         ResScheduler.getTempResource(url,function(param1:MovieClip, param2:ApplicationDomain):*
         {
            var onStop:Function;
            var stopFrame:int = 0;
            var labels:Array = null;
            var noFrameLabel:Boolean = false;
            var i:uint = 0;
            var label:FrameLabel = null;
            var movie:MovieClip = param1;
            var domain:ApplicationDomain = param2;
            ProgressFullSprite.close();
            if(frame is String)
            {
               labels = movie.currentLabels;
               noFrameLabel = true;
               i = 0;
               while(i < labels.length)
               {
                  label = labels[i];
                  if(label.name == frame)
                  {
                     stopFrame = label.frame;
                     noFrameLabel = false;
                     break;
                  }
                  i++;
               }
               if(noFrameLabel)
               {
                  throw Error("playable frame not find is MovieClip");
               }
            }
            else
            {
               stopFrame = frame;
            }
            onStop = function():void
            {
               movie.stop();
               movie.addFrameScript(stopFrame,null);
               if(isRemoveAuto)
               {
                  ModalDialogManager.getInstance().removeModalDialog(movie);
                  InteractUtil.applyCallback(callback);
               }
               else
               {
                  InteractUtil.applyCallback(callback,[function():*
                  {
                     ModalDialogManager.getInstance().removeModalDialog(movie);
                  }]);
               }
            };
            movie.addFrameScript(stopFrame,onStop);
            ModalDialogManager.getInstance().addModalDialog(movie,AlignType.NONE);
            movie.gotoAndPlay(1);
         },cls);
      }
      
      public static function playMov(param1:MovieClip, param2:Function = null, param3:* = null) : *
      {
         var onStop:Function;
         var frame:int = 0;
         var labels:Array = null;
         var noFrameLabel:Boolean = false;
         var i:uint = 0;
         var label:FrameLabel = null;
         var movie:MovieClip = param1;
         var callback:Function = param2;
         var end:* = param3;
         if(end == null)
         {
            frame = movie.totalFrames - 1;
         }
         else if(end is String)
         {
            labels = movie.currentLabels;
            noFrameLabel = true;
            i = 0;
            while(i < labels.length)
            {
               label = labels[i];
               if(label.name == end)
               {
                  frame = label.frame;
                  noFrameLabel = false;
                  break;
               }
               i++;
            }
            if(noFrameLabel)
            {
               throw Error("playable frame not find is MovieClip");
            }
         }
         else
         {
            frame = end;
         }
         onStop = function():void
         {
            movie.stop();
            movie.addFrameScript(frame,null);
            InteractUtil.applyCallback(callback);
         };
         movie.addFrameScript(frame,onStop);
         movie.gotoAndPlay(1);
      }
      
      public static function loadAndPlayComicMov(param1:String, param2:String, param3:Function, param4:Boolean = true) : void
      {
         var url:String = param1;
         var cls:String = param2;
         var callback:Function = param3;
         var isGragBg:Boolean = param4;
         forSvc(ITaskHelper,function(param1:ITaskHelper):*
         {
            param1.load_PlayComic(url,cls,callback,null,isGragBg);
         });
      }
      
      public static function loadAndPlayPetStartMov(param1:int, param2:GComponent, param3:Function = null, param4:int = 1) : void
      {
         var panel:AQGPanel = null;
         var gender:int = 0;
         var afterPanelShow:Function = null;
         var raceId:int = param1;
         var bgContainer:GComponent = param2;
         var callback:Function = param3;
         var resType:int = param4;
         panel = new AQGPanel(bgContainer);
         gender = 0;
         afterPanelShow = function():*
         {
            var names:Array;
            var domain:ApplicationDomain = null;
            panel.visible = false;
            domain = ApplicationDomainGetter.getTempDomain();
            names = [];
            if(resType == 1)
            {
               names.push("mmo.battle.action.Action_FullScreen_Background" + raceId + "_4");
               names.push("mmo.battle.action.Action_FullScreen_Foreground" + raceId + "_4");
            }
            else if(resType == 2)
            {
               names.push("mmo.battle.action.Action_FullScreen_Foreground" + raceId + "_4");
            }
            else
            {
               names.push("mmo.battle.action.Action_FullScreen_Background" + raceId + "_4");
            }
            ActUtil.lockScreen(true);
            ProgressFullSprite.show();
            ResScheduler.getResourceList("battleaction/action" + raceId,function(param1:Array):*
            {
               var movies:Array = param1;
               ResScheduler.getResource("pet/petcommonstartmov/petcommonmov_res",function(param1:MovieClip):*
               {
                  var hasSLabel:Boolean;
                  var labelsS:Array;
                  var j:uint;
                  var sameFrame:int;
                  var i:int;
                  var container:Sprite = null;
                  var forgeRes:MovieClip = null;
                  var checkResFrame:Function = null;
                  var labelS:FrameLabel = null;
                  var mI:MovieClip = null;
                  var content:MovieClip = null;
                  var halfMov:MovieClip = param1;
                  ProgressFullSprite.close();
                  container = new Sprite();
                  forgeRes = movies[movies.length - 1];
                  hasSLabel = false;
                  labelsS = forgeRes.currentLabels;
                  j = 0;
                  while(j < labelsS.length)
                  {
                     labelS = labelsS[j];
                     if(labelS.name == "s")
                     {
                        hasSLabel = true;
                        break;
                     }
                     j++;
                  }
                  if(hasSLabel)
                  {
                     forgeRes.gotoAndPlay("s");
                  }
                  else
                  {
                     forgeRes.gotoAndPlay(1);
                  }
                  sameFrame = forgeRes.currentFrame;
                  i = 0;
                  while(i < movies.length)
                  {
                     container.addChild(movies[i]);
                     mI = movies[i];
                     mI.gotoAndPlay(sameFrame);
                     content = mI.getChildByName("scale") as MovieClip;
                     if(Boolean(content))
                     {
                        content.gotoAndPlay(sameFrame);
                     }
                     i++;
                  }
                  checkResFrame = function():*
                  {
                     var panelDO:DisplayObjectContainer = null;
                     var SCALE:Number = NaN;
                     if(forgeRes.currentFrameLabel == "e" || forgeRes.currentFrame == forgeRes.totalFrames)
                     {
                        ModalDialogManager.getInstance().removeModalDialog(container);
                        EnterFrameManager.instance.removeFun(checkResFrame);
                        panel.visible = true;
                        ActMovieHelper.shake(panel,20,10,0.05,function():*
                        {
                           ActUtil.lockScreen(false);
                        });
                        halfMov.mouseEnabled = false;
                        halfMov.mouseChildren = false;
                        panelDO = panel.displayObject as DisplayObjectContainer;
                        if(Boolean(panelDO))
                        {
                           panelDO.addChild(halfMov);
                           SCALE = LoaderContainer.stageHeight / LoaderContainer.stageHeight;
                           halfMov.scaleX = SCALE;
                           halfMov.scaleY = SCALE;
                           halfMov.gotoAndPlay(1);
                        }
                        panel.regClickFunc("btnClose",function():*
                        {
                           panel.close();
                           applyCallback(callback);
                           if(Boolean(halfMov.parent))
                           {
                              halfMov.parent.removeChild(halfMov);
                           }
                        });
                     }
                  };
                  EnterFrameManager.instance.registerFun(checkResFrame,null,1);
                  ModalDialogManager.getInstance().addModalDialog(container,AlignType.NONE);
               },"mmo.pet.startmov." + (gender == 1 ? "Common" : "Female"),null,null,ResPriority.NORMAL,true,domain);
            },names,function(param1:IOErrorEvent):*
            {
               ProgressFullSprite.close();
               ActUtil.lockScreen(false);
               panel.visible = true;
               throw new IOError(param1.text,param1.errorID);
            },null,ResPriority.NORMAL,true,domain);
         };
         forSvc(IPetDictionaryDataService,function(param1:IPetDictionaryDataService):*
         {
            gender = param1.getDataItemByRaceId(raceId).sex;
            panel.then(afterPanelShow).show(AlignType.MIDDLE_CENTER);
         });
      }
      
      public static function loadAndPlayPetStartMovWithUrl(param1:int, param2:String, param3:String, param4:Function = null, param5:CompactDomain = null) : void
      {
         var raceId:int = param1;
         var fguiUrl:String = param2;
         var cls:String = param3;
         var callback:Function = param4;
         var domain:CompactDomain = param5;
         ActUtil.lockScreen(true);
         if(domain == null)
         {
            domain = SceneDomain.instance.getActMovieDomain();
         }
         Loader.load(fguiUrl,function():*
         {
            ActUtil.lockScreen(false);
            var _loc1_:GComponent = Loader.createObject(fguiUrl,cls).asCom;
            ActMovieHelper.loadAndPlayPetStartMov(raceId,_loc1_,callback);
         },null,Loader.FUI,domain);
      }
      
      public static function shake(param1:GComponent, param2:Number = 6, param3:int = 8, param4:Number = 0.05, param5:Function = null) : void
      {
         var originX:Number = NaN;
         var count:int = 0;
         var direction:int = 0;
         var target:GComponent = param1;
         var strength:Number = param2;
         var times:int = param3;
         var time:Number = param4;
         var callback:Function = param5;
         var doShake:Function = function():void
         {
            if(count >= times)
            {
               TweenLite.to(target,time,{
                  "x":originX,
                  "onComplete":function():void
                  {
                     callback && callback();
                  }
               });
               return;
            }
            direction = count % 2 == 0 ? 1 : -1;
            TweenLite.to(target,time,{
               "x":originX + strength * direction,
               "onComplete":function():void
               {
                  ++count;
                  doShake();
               }
            });
         };
         originX = Number(target.x);
         count = 0;
         direction = 1;
         doShake();
      }
      
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public static function loadAndAddParticleAnimationToPanel(param1:String, param2:GComponent, param3:Function = null) : void
      {
         var type:String = param1;
         var panel:GComponent = param2;
         var callback:Function = param3;
         var domain:ApplicationDomain = ApplicationDomainGetter.getTempDomain();
         ActUtil.lockScreen(true);
         ResScheduler.getResource("pet/particleanimation/particleanimation_" + type,function(param1:MovieClip):*
         {
            var _loc3_:Number = NaN;
            ActUtil.lockScreen(false);
            param1.mouseEnabled = false;
            param1.mouseChildren = false;
            var _loc2_:DisplayObjectContainer = panel.displayObject as DisplayObjectContainer;
            if(Boolean(_loc2_))
            {
               _loc2_.addChild(param1);
               _loc3_ = LoaderContainer.stageHeight / LoaderContainer.stageHeight;
               param1.scaleX = _loc3_;
               param1.scaleY = _loc3_;
               param1.gotoAndPlay(1);
            }
            applyCallback(callback);
         },"mmo.pet.particleanimation." + type,null,null,ResPriority.NORMAL,true,domain);
      }
   }
}

