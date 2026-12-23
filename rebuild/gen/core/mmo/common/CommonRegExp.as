// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class CommonRegExp
   {
      
      public static const BAITIAN_ID_PATTERN:String = "[0-9]{5,10}";
      
      public static const QQ_PATTERN:String = "[0-9]{5,15}";
      
      public static const TEL_PATTERN:String = "[0-9]{5,12}";
      
      public static const EMAIL_PATTERN:String = "\\w+([-_.]\\w+)*@\\w+([-_.]\\w+)*\\.\\w+([-_.]\\w+)*";
      
      public static const POSTAL_CODE_PATTERN:String = "[0-9]{6,6}";
      
      public static const PASSWORD_PATTERN:String = "[a-zA-Z0-9]+";
      
      public static const REAL_NAME_PATTERN:String = "^[一-龥豈-鶴·s]{2,20}$";
      
      public static const ID_CARD_PATTERN:String = "^[0-9]{17}[0-9xX]{1}$";
      
      public function CommonRegExp()
      {
         super();
      }
   }
}

