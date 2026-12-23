// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.battlecardface.IBattleCardFaceService;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.interfaces.tips.ITips;
   
   public class BattleCardFaceTips extends Sprite implements ITips
   {
      
      private var _loadingStyleSvc:IBattleLoadingStyleService = ServiceContainer.getService(IBattleLoadingStyleService);
      
      private var _cardFaceSvc:IBattleCardFaceService = ServiceContainer.getService(IBattleCardFaceService);
      
      private var _res:Sprite;
      
      public function BattleCardFaceTips()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var id:String = null;
         var sp:Sprite = null;
         var params:Object = param1;
         var res:Sprite = param2;
         this._res = res;
         this.addChild(this._res);
         id = params["styleId"];
         DisplayUtil.clearContainer(this._res["spStyle"]);
         sp = new Sprite();
         this._res["spStyle"].addChild(sp);
         this._loadingStyleSvc.loadStyleRes([1],function(param1:Sprite):*
         {
            var content:Sprite = param1;
            if(sp != null)
            {
               removeText(content);
               ActUtil.setVisible(content["mcprogress"],false);
               _cardFaceSvc.loadCardFaceRes(parseInt(id),{
                  "isLeft":true,
                  "playerName":UserInfo.nickName,
                  "v":"NO.1"
               },function(param1:int, param2:Sprite, param3:ApplicationDomain):*
               {
                  content["spLAvatar"].addChild(param2);
               },null);
               sp.addChild(content);
            }
         },null);
      }
      
      private function removeText(param1:DisplayObject) : void
      {
         var _loc2_:int = 0;
         if(param1 is TextField)
         {
            if(param1.name != "")
            {
               ActUtil.setText(param1 as TextField,"");
            }
         }
         else if(param1 is DisplayObjectContainer)
         {
            _loc2_ = 0;
            while(_loc2_ < (param1 as DisplayObjectContainer).numChildren)
            {
               this.removeText((param1 as DisplayObjectContainer).getChildAt(_loc2_));
               _loc2_++;
            }
         }
      }
   }
}

