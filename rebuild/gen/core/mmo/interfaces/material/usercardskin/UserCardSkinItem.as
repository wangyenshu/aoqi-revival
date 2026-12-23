// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.usercardskin
{
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class UserCardSkinItem extends Material
   {
      
      private var _linkObtain:String;
      
      private var _isOnline:Boolean;
      
      private var _isFurtureOnline:Boolean;
      
      public function UserCardSkinItem(param1:int, param2:String, param3:String, param4:String, param5:String = "")
      {
         super(param1,MaterialTypes.USERCARD_SKIN,param2,0,0,false,1,false,1,param2,param5);
         this._linkObtain = param3;
         this._isFurtureOnline = false;
         if(Boolean(StringUtil.isNullOrEmpty(param4)) || param4 == "0")
         {
            this._isOnline = false;
         }
         else if(param4 == "1")
         {
            this._isOnline = true;
         }
         else
         {
            this._isOnline = true;
            if(DateUtil.getServerTimeInMS() < DateUtil.parse(param4,true).getTime())
            {
               this._isFurtureOnline = true;
            }
         }
      }
      
      public function get linkObtain() : String
      {
         return this._linkObtain;
      }
      
      override public function get isOnline() : Boolean
      {
         return this._isOnline;
      }
      
      public function get isFurtureOnline() : Boolean
      {
         return this._isFurtureOnline;
      }
   }
}

