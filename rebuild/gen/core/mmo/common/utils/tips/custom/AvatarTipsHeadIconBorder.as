// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.tips.ITips;
   
   public class AvatarTipsHeadIconBorder extends Sprite implements ITips
   {
      
      private var _res:Sprite;
      
      public function AvatarTipsHeadIconBorder()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         this._res = param2;
         this.addChild(this._res);
         var _loc3_:int = int(param1["id"]);
         DisplayUtil.clearContainer(this._res["spContainer"]);
         var _loc4_:IAvatarService = ServiceContainer.getService(IAvatarService);
         _loc4_.addHeadIconBorder(this._res["spContainer"],null,100,_loc3_);
      }
   }
}

