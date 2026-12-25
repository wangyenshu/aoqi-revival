// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.components
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buddy.IBuddyService;
   import mmo.interfaces.superstar.ISuperStarService;
   import mmo.interfaces.usercard.IUserCardService;
   import mmo.util.component.infosp.InfoSp;
   
   public class RankRecordExtItem
   {
      
      private var _res:Sprite;
      
      private var _shareContent:Object;
      
      private var _infoSp:InfoSp;
      
      private var _clickHelper:ClickHelper;
      
      private var _curInfo:Object;
      
      public function RankRecordExtItem(param1:Sprite, param2:Object, param3:Boolean = false)
      {
         super();
         this._res = param1;
         this._shareContent = param2;
         this.injectHandle();
         this.initClickHelper();
         if(param3)
         {
            this._infoSp = new InfoSp(this._res);
         }
         this.dismiss();
      }
      
      private function injectHandle() : void
      {
         this._shareContent["updateByInfo"] = this.updateByInfo;
      }
      
      public function updateByInfo(param1:Object) : void
      {
         if(param1 == null)
         {
            this.dismiss();
            return;
         }
         this._res.visible = true;
         this._curInfo = param1;
         if(this._infoSp != null)
         {
            this._infoSp.show(param1);
         }
         var _loc2_:SimpleButton = this._res["btnBuddy"];
         var _loc3_:SimpleButton = this._res["btnFlower"];
         if(this._curInfo.info_n == UserInfo.userName)
         {
            if(_loc2_ != null)
            {
               _loc2_.visible = false;
            }
            if(_loc3_ != null)
            {
               _loc3_.visible = false;
            }
         }
         else
         {
            if(_loc2_ != null)
            {
               _loc2_.visible = true;
            }
            if(_loc3_ != null)
            {
               _loc3_.visible = true;
            }
         }
      }
      
      private function initClickHelper() : void
      {
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regClickFunc("btnBuddy",this.onBuddyClick);
         this._clickHelper.regClickFunc("btnFlower",this.onFlowerClick);
         this._clickHelper.regClickFunc("btnName",this.onNameClick);
         var _loc1_:Sprite = this._res["btnName"];
         if(_loc1_ != null)
         {
            _loc1_.buttonMode = true;
            _loc1_.mouseChildren = false;
         }
         var _loc2_:Sprite = this._res["btnFlower"];
         if(_loc2_ != null)
         {
            _loc2_.buttonMode = true;
            _loc2_.mouseChildren = false;
            TipsManager.getInstance().removeTips(_loc2_);
            TipsManager.getInstance().addTips(_loc2_,"赠花");
         }
      }
      
      private function get userName() : String
      {
         return this._curInfo.info_n;
      }
      
      private function onBuddyClick() : void
      {
         var _loc1_:IBuddyService = ServiceContainer.getService(IBuddyService) as IBuddyService;
         if(_loc1_.isBuddy(this.userName))
         {
            NewDialog.showFailMessage("该用户已经是你的好友。");
            return;
         }
         if(_loc1_.isBlock(this.userName))
         {
            _loc1_.setBuddyBlockStatus(this.userName,false);
         }
         _loc1_.sendAddBuddyRequest(this.userName);
      }
      
      private function onFlowerClick() : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc1_:ISuperStarService = ServiceContainer.getService(ISuperStarService);
         _loc1_.showFlowerWorkShop(this.userName);
      }
      
      private function onNameClick() : void
      {
         var userName:String = null;
         userName = this._curInfo.info_n;
         ServiceContainer.instance.tryGetService(IUserCardService,function onGetService(param1:IUserCardService, param2:Object):void
         {
            param1.showUserCardByUsername(userName);
         });
      }
      
      private function dismiss() : void
      {
         this._res.visible = false;
      }
   }
}

