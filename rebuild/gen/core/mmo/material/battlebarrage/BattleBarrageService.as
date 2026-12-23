// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.GlobalVariable;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.battlebarrage.BattleBarrage;
   import mmo.interfaces.material.battlebarrage.BattleBarrageIconType;
   import mmo.interfaces.material.battlebarrage.IBattleBarrageService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractUtil;
   
   public class BattleBarrageService extends AbstractMaterialService implements IBattleBarrageService
   {
      
      private static const DATA:Object = {
         "1":new BattleBarrage(1,"无极神耀","和我打过后，你会发现：人间不值得#一首凉凉送给你！#确认过眼神，你是我要碾压的人#我也想低调点，但是实力不允许啊！#你对我的力量一无所知","内含5个宣言<br>1.和我打过后，你会发现：人间不值得<br>2.一首凉凉送给你！<br>3.确认过眼神，你是我要碾压的人<br>4.我也想低调点，但是实力不允许啊！<br>5.你对我的力量一无所知","",0,0,""),
         "2":new BattleBarrage(2,"7周年","火力全开！是兄弟就来“啃”我#认识一下，我就是7周年的王#我觉得你今天怪怪的，怪可怜#无兄弟，不奥奇，不打不相识","内含4个宣言<br>1.火力全开！是兄弟就来“啃”我<br>2.认识一下，我就是7周年的王<br>3.我觉得你今天怪怪的，怪可怜<br>4.无兄弟，不奥奇，不打不相识","",0,0,""),
         "3":new BattleBarrage(3,"竞技之王","输了不是你的错，只怪我太强了#出场嚣张，丝毫不慌#无敌是多么寂寞#你怎么回事，小老弟！","内含4个宣言<br>1.输了不是你的错，只怪我太强了<br>2.出场嚣张，丝毫不慌<br>3.无敌是多么寂寞<br>4.你怎么回事，小老弟！","",0,0,""),
         "4":new BattleBarrage(4,"无烬爆炸","轰你上天，和太阳肩并肩#一人爆炸，全队升天#是我给你自由过了火#不要惹我，我会喷火#你想要几成熟","内含5个宣言<br>1.轰你上天，和太阳肩并肩<br>2.一人爆炸，全队升天<br>3.是我给你自由过了火<br>4.不要惹我，我会喷火<br>5.你想要几成熟","",0,0,""),
         "5":new BattleBarrage(5,"百星慈善家","我的小目标已达成，你呢？#钻秒一切，所向披靡#我和你的差距只差一颗百星#其实！百星真的很爽！","内含4个宣言<br>1.我的小目标已达成，你呢？<br>2.钻秒一切，所向披靡<br>3.我和你的差距只差一颗百星<br>4.其实！百星真的很爽！","",0,0,""),
         "6":new BattleBarrage(6,"秩序女神（语音）","带上我，你就已经赢了#为你而战，是我的荣耀#我以秩序的名义起誓，护你万年#闪耀我的光辉，引领你走向胜利","内含4个宣言<br>1.带上我，你就已经赢了<br>2.为你而战，是我的荣耀<br>3.我以秩序的名义起誓，护你万年<br>4.闪耀我的光辉，引领你走向胜利","",0,1,""),
         "7":new BattleBarrage(7,"热海盛夏","不要靠近这场战斗，你会变得不幸#狂风巨浪将至，准备好做我对手了吗？#没有强劲的对手，夏天都变得无趣了许多！#只有胜利才是最激动人心的！","内含4个宣言<br>1.不要靠近这场战斗，你会变得不幸<br>2.狂风巨浪将至，准备好做我对手了吗？<br>3.没有强劲的对手，夏天都变得无趣了许多！<br>4.只有胜利才是最激动人心的！","",0,0,""),
         "8":new BattleBarrage(8,"VIP9周年","牛还是我牛啊！#我看不懂，但是我大受震撼#我压1钻石这局我赢了#干得漂亮！","内含4个宣言<br>1.牛还是我牛啊！<br>2.我看不懂，但是我大受震撼<br>3.我压1钻石这局我赢了<br>4.干得漂亮！","",0,0,""),
         "9":new BattleBarrage(9,"2022新春之愿","新的一年，我要一夜暴富！#接招吧！好运攻击，祝你好运连连！#让圣光击碎你吧，这叫岁岁平安~#看我龙腾虎跃、龙吟虎啸、虎超龙骧~#是对手也是朋友，一定要开心鸭！","内含5个宣言<br>1.新的一年，我要一夜暴富！<br>2.接招吧！好运攻击，祝你好运连连！<br>3.让圣光击碎你吧，这叫岁岁平安~<br>4.看我龙腾虎跃、龙吟虎啸、虎超龙骧~<br>5.是对手也是朋友，一定要开心鸭！","",0,0,""),
         "10":new BattleBarrage(10,"奇迹穹影","想赢我？你很需要一个奇迹。#给你一个触碰到我的机会。#再来再来！让我们战个痛快！#愿奇迹女神降临！让所有战斗都所向披靡！","内含4个宣言<br>1.想赢我？你很需要一个奇迹。<br>2.给你一个触碰到我的机会。<br>3.再来再来！让我们战个痛快！<br>4.愿奇迹女神降临！让所有战斗都所向披靡！","",0,0,""),
         "11":new BattleBarrage(11,"甜心陷阱","你的攻击就像棉花糖一样，轻飘飘的。#不是所有的战斗，都值得被我铭记。#太无聊啦！我的思绪都要飘到外太空了！#世界上没有完美的存在，除了我~","内含4个宣言<br>1.你的攻击就像棉花糖一样，轻飘飘的。<br>2.不是所有的战斗，都值得被我铭记。<br>3.太无聊啦！我的思绪都要飘到外太空了！<br>4.世界上没有完美的存在，除了我~","",0,0,""),
         "12":new BattleBarrage(12,"圣主龙威","你想撼动巨龙？再回去练练吧！#不是所有的战斗，都值得我全力以赴。#听到了吗？那是你被击溃的声音。#胜败乃兵家常事，遇到我算你倒霉。","内含4个宣言<br>1.你想撼动巨龙？再回去练练吧！<br>2.不是所有的战斗，都值得我全力以赴。<br>3.听到了吗？那是你被击溃的声音。<br>4.胜败乃兵家常事，遇到我算你倒霉。","btnNewAct_xingjidiamondlongzhu_showMainPanel",1,0,""),
         "13":new BattleBarrage(13,"希望湮尽","赢我这件事，不存在希望。#又是一场无聊的战斗。#快点结束吧，我的休息时间要到了。#你的攻击，给我挠痒痒都不够。","内含4个宣言<br>1.赢我这件事，不存在希望。<br>2.又是一场无聊的战斗。<br>3.快点结束吧，我的休息时间要到了。<br>4.你的攻击，给我挠痒痒都不够。","",0,0,""),
         "14":new BattleBarrage(14,"月圆之夜","今天不仅要赏月，更要赏我如何将你击败#我将代表月亮消灭你！#月光之下，无处遁形！#月圆人‘散’，不过是因为我即将击败你#月光将照亮我的铁血霸业！","内含5个宣言<br>1.今天不仅要赏月，更要赏我如何将你击败<br>2.我将代表月亮消灭你！<br>3.月光之下，无处遁形<br>4.月圆人‘散’，不过是因为我即将击败你<br>5.月光将照亮我的铁血霸业！","btnNewAct_eternalbattlefield_showMainPanel",1,0,"A")
      };
      
      private static const CONFIG_KEY_ISWATCHME:String = "battlebarrage_iswatchme";
      
      private static const CONFIG_KEY_PLAYSPEED:String = "battlebarrage_playspeed";
      
      private static const CONFIG_KEY_ISOPENCV:String = "battlebarrage_isopencv";
      
      private var _isWatchMe:Boolean = true;
      
      private var _isOpenCV:Boolean = true;
      
      private var _playSpeed:Number = 1;
      
      private var _curUseId:int;
      
      private var _curUseIndex:int;
      
      private var _soundChannel:SoundChannel = null;
      
      public function BattleBarrageService()
      {
         super();
      }
      
      private static function setWaitingView(param1:Sprite, param2:Number, param3:Number, param4:Sprite = null) : void
      {
         var cls:Class = null;
         var movie:MovieClip = null;
         var min:Number = NaN;
         var container:Sprite = param1;
         var width:Number = param2;
         var height:Number = param3;
         var waitingMovie:Sprite = param4;
         if(waitingMovie == null)
         {
            waitingMovie = new Sprite();
            if(ApplicationDomain.currentDomain.hasDefinition("mmo.common.viewloader.WaitingMovie"))
            {
               cls = ApplicationDomain.currentDomain.getDefinition("mmo.common.viewloader.WaitingMovie") as Class;
               movie = new cls() as MovieClip;
               min = width > height ? height : width;
               if(min > 0 && min < movie.width)
               {
                  movie.width = min;
                  movie.height = min;
               }
               waitingMovie.addChild(movie);
            }
            else
            {
               ResScheduler.getResource("library_res/common_res_progress",function(param1:MovieClip):void
               {
                  if(container == null || waitingMovie.parent == null)
                  {
                     return;
                  }
                  waitingMovie.addChild(param1);
                  var _loc2_:Number = width > height ? height : width;
                  if(_loc2_ > 0 && _loc2_ < param1.width)
                  {
                     param1.width = _loc2_;
                     param1.height = _loc2_;
                  }
               },"mmo.common.viewloader.WaitingMovie",null,null,ResPriority.HIGHEST);
            }
         }
         movie.x = 220;
         movie.y = 190;
         waitingMovie.addEventListener(Event.REMOVED_FROM_STAGE,function(param1:Event):void
         {
            var _loc2_:Sprite = param1.target as Sprite;
            DisplayUtil.stop(_loc2_);
         },false,0,true);
         container.addChild(waitingMovie);
      }
      
      public function getBarrage(param1:int) : BattleBarrage
      {
         return DATA[param1.toString()];
      }
      
      public function getAllBarrage() : Array
      {
         var _loc2_:BattleBarrage = null;
         var _loc1_:Array = [];
         for each(_loc2_ in DATA)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function get isWatchMe() : Boolean
      {
         return this._isWatchMe;
      }
      
      public function get playSpeed() : Number
      {
         return this._playSpeed;
      }
      
      public function get curUseId() : int
      {
         return this._curUseId;
      }
      
      public function get curUseIndex() : int
      {
         return this._curUseIndex;
      }
      
      public function get isOpenCV() : Boolean
      {
         return this._isOpenCV;
      }
      
      public function transformToClientId(param1:int) : Array
      {
         return [Math.floor(param1 / 1000),Math.floor(param1 % 1000)];
      }
      
      public function gotoGet(param1:int) : void
      {
         var arr:Array = null;
         var commonHud:ICommonHud = null;
         var newAct:INewActivityService = null;
         var params:Object = null;
         var serviceName:String = null;
         var functionName:String = null;
         var id:int = param1;
         var barrage:BattleBarrage = this.getBarrage(id);
         if(StringUtil.isNullOrEmpty(barrage.activity))
         {
            NewDialog.showFailMessage("已绝版");
            return;
         }
         ModalDialogManager.getInstance().clearAll();
         arr = barrage.activity.split("_");
         if(arr.length == 1)
         {
            InteractUtil.jumpScene(arr[0]);
         }
         else
         {
            switch(arr[0])
            {
               case "arrow":
                  InteractUtil.addGuideArrowByKey(arr[1]);
                  break;
               case "hud":
                  commonHud = ServiceContainer.getService(ICommonHud);
                  commonHud.showHudPanel(arr[1]);
                  break;
               case "newact":
               case "btnNewAct":
                  newAct = ServiceContainer.getService(INewActivityService);
                  params = arr.length > 2 ? arr[2] : null;
                  newAct.loadAndInitNormalActivity(arr[1],params);
                  break;
               case "service":
                  arr.shift();
                  serviceName = arr.shift();
                  functionName = arr.shift();
                  ProgressFullSprite.show();
                  ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     var _loc3_:Function = param1[functionName] as Function;
                     _loc3_.apply(null,arr);
                  });
            }
         }
      }
      
      public function set isWatchMe(param1:Boolean) : void
      {
         this._isWatchMe = param1;
         LocalStore.setValue(CONFIG_KEY_ISWATCHME,param1,UserInfo.userName);
      }
      
      public function set playSpeed(param1:Number) : void
      {
         this._playSpeed = param1;
         LocalStore.setValue(CONFIG_KEY_PLAYSPEED,param1,UserInfo.userName);
      }
      
      public function set isOpenCV(param1:Boolean) : void
      {
         this._isOpenCV = param1;
         LocalStore.setValue(CONFIG_KEY_ISOPENCV,param1,UserInfo.userName);
      }
      
      public function showList(param1:Function = null) : Sprite
      {
         var container:Sprite = null;
         var svc:BattleBarrageService = null;
         var domain:ApplicationDomain = null;
         var showCallback:Function = param1;
         container = new Sprite();
         svc = this;
         domain = ApplicationDomainGetter.getTempDomain();
         setWaitingView(container,100,100);
         LoadResUtil.getResInDomian("material/battlebarrage_res","mmo.material.battlebarrage.BarragePanel",function(param1:Sprite):void
         {
            new BattleBarragePanel(param1,svc,domain);
            container.addChild(param1);
            InteractUtil.applyCallback(showCallback);
         },domain,false);
         return container;
      }
      
      public function getBarrageRes(param1:int, param2:int, param3:int, param4:int = 0, param5:int = 0, param6:ApplicationDomain = null, param7:Boolean = true, param8:Function = null) : Sprite
      {
         var setWord:Function = null;
         var iconType:int = param1;
         var id:int = param2;
         var wordIndex:int = param3;
         var width:int = param4;
         var height:int = param5;
         var domain:ApplicationDomain = param6;
         var isLeft:Boolean = param7;
         var callback:Function = param8;
         setWord = function(param1:MaterialViewContainer):void
         {
            var _loc2_:Sprite = param1.getChildByName("view") as Sprite;
            var _loc3_:MovieClip = _loc2_.getChildByName("mcWord") as MovieClip;
            _loc3_.gotoAndStop(wordIndex + 1);
            InteractUtil.applyCallback(callback);
         };
         var cls:String = "mmo.battlebarrage.BarrageRes_" + id + "_" + iconType;
         var url:String = "battlebarrage/barrageres_" + id;
         if(iconType == BattleBarrageIconType.BATTLE)
         {
            cls += isLeft ? "_L" : "_R";
         }
         return new MaterialViewContainer(id,cls,url,setWord,null,width,height,true,domain);
      }
      
      internal function setUse(param1:int, param2:int, param3:Function, param4:Function) : void
      {
         var onRes:Function = null;
         var id:int = param1;
         var index:int = param2;
         var callback:Function = param3;
         var errorHandler:Function = param4;
         onRes = function(param1:SocketClientEvent):void
         {
            var _loc2_:String = null;
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_6",onRes);
            if(param1.params.r != 1)
            {
               _loc2_ = "设置失败:" + param1.params.r;
               if(ConfigReader.instance.debug)
               {
                  _loc2_ += ",注意约定：发送后端id = id*1000";
               }
               NewDialog.showFailMessage(_loc2_);
               InteractUtil.applyCallback(errorHandler);
            }
            else
            {
               after();
            }
         };
         var after:Function = function():void
         {
            _curUseId = id;
            _curUseIndex = index;
            if(callback != null)
            {
               callback.apply();
            }
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_6",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_6",{
            "id":id,
            "n":index
         });
      }
      
      internal function unUse(param1:Function) : void
      {
         var onRes:Function = null;
         var callback:Function = param1;
         onRes = function(param1:SocketClientEvent):void
         {
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_3",onRes);
            if(param1.params.r != 1)
            {
               NewDialog.showFailMessage("设置失败:" + param1.params.r);
            }
            else
            {
               after();
            }
         };
         var after:Function = function():void
         {
            _curUseId = -1;
            _curUseIndex = -1;
            if(callback != null)
            {
               callback.apply();
            }
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_3",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_3",{"id":1});
      }
      
      public function playCV(param1:BattleBarrage, param2:int, param3:ApplicationDomain) : void
      {
         if(!param1.hasCV)
         {
            return;
         }
         if(this._soundChannel != null)
         {
            this._soundChannel.stop();
            this._soundChannel = null;
         }
         var _loc4_:String = param1.getCVCls(param2);
         if(param3.hasDefinition(_loc4_))
         {
            this._soundChannel = (InstanceUtil.getInstance(_loc4_,param3) as Sound).play();
         }
      }
      
      public function stopCV() : void
      {
         if(this._soundChannel != null)
         {
            this._soundChannel.stop();
            this._soundChannel = null;
         }
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
         this.initConfig();
         this.initUse();
      }
      
      private function initItems() : void
      {
         this.materialsMap = DATA;
      }
      
      private function initConfig() : void
      {
         var _loc1_:Object = null;
         _loc1_ = LocalStore.getValue(CONFIG_KEY_ISWATCHME,UserInfo.userName);
         if(_loc1_ != null)
         {
            this._isWatchMe = _loc1_;
         }
         _loc1_ = LocalStore.getValue(CONFIG_KEY_PLAYSPEED,UserInfo.userName);
         if(_loc1_ != null)
         {
            this._playSpeed = Number(_loc1_);
         }
      }
      
      private function onLoadData(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener("3_1_1",this.onLoadData);
         var _loc2_:Array = param1.params.cbi;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_]["type"] == 4)
            {
               this._curUseId = _loc2_[_loc3_]["id"];
               this._curUseIndex = _loc2_[_loc3_]["num"];
               break;
            }
            _loc3_++;
         }
         onInited();
      }
      
      private function initUse() : void
      {
         if(GlobalVariable.instance.getVar("3_1_1") == null)
         {
            SocketClient.instance.addEventListener("3_1_1",this.onLoadData);
         }
         else
         {
            this.onLoadData(GlobalVariable.instance.getVar("3_1_1") as SocketClientEvent);
         }
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserMaterial = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.BATTLE_BARRAGE) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserMaterial(_loc7_,this.materialType,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.BATTLE_BARRAGE;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):void
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:BattleBarrageCreator = new BattleBarrageCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:BattleBarrageCreator = new BattleBarrageCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:BattleBarrageCreator = new BattleBarrageCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

