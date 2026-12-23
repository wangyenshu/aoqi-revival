// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import com.adobe.utils.StringUtil;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.tips.ITips;
   
   public class AvatarTipsSmallView extends Sprite implements ITips
   {
      
      private const ArrayDefaultCloth:Array = [2,5,6,7];
      
      private const ArrayDefaultCloth_NewbeeClothes:Array = [2,5,6,7,8,10,11];
      
      private const ArrayDefaultClothNewModel:Array = [3211,3212,3213,3214,3215,3216,3217];
      
      private const ArraySpecNoNeedDefaultCloth:Array = [5603,5622,5623];
      
      private var _res:Sprite;
      
      public function AvatarTipsSmallView()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var _loc12_:int = 0;
         this._res = param2;
         this.addChild(this._res);
         var _loc3_:String = param1["ids"];
         var _loc4_:Boolean = Boolean(int(param1["isNew"]));
         var _loc5_:Boolean = Boolean(int(param1["needNewbeeCloth"]));
         if(StringUtil.isNullOrEmpty(_loc3_))
         {
            _loc3_ = "";
         }
         var _loc6_:Array = _loc3_.split(";");
         if(_loc6_ == null)
         {
            _loc6_ = [];
         }
         var _loc7_:Boolean = true;
         if(_loc6_.length == 1)
         {
            _loc12_ = int(_loc6_[0]);
            _loc7_ = this.ArraySpecNoNeedDefaultCloth.indexOf(_loc12_) < 0;
         }
         if(_loc7_)
         {
            if(_loc4_)
            {
               _loc6_ = this.ArrayDefaultClothNewModel.concat(_loc6_);
            }
            else if(_loc5_)
            {
               _loc6_ = this.ArrayDefaultCloth_NewbeeClothes.concat(_loc6_);
            }
            else
            {
               _loc6_ = this.ArrayDefaultCloth.concat(_loc6_);
            }
         }
         var _loc8_:IAvatarService = ServiceContainer.getService(IAvatarService);
         var _loc9_:IAlbumAvatarProxy = _loc8_.getAlbumAvatarProxy(false);
         var _loc10_:AvatarInfo = new AvatarInfo();
         _loc10_.setAvatarInfoWithString(_loc6_.join(";"));
         _loc9_.setAvatarInfoWithCustomParts(_loc10_,SkinPosInfo.XIAN_SHI__XING_XIANG_KA_ALL);
         DisplayUtil.clearContainer(this._res["container"]);
         var _loc11_:Sprite = _loc9_.getSprite();
         this._res["container"].addChild(_loc11_);
      }
   }
}

