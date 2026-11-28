# [ГЕНЕРОВАНО] rails new — паролі й токени не потрапляють у лог (NFR-S1); [ВЛАСНЕ] — також дані картки (number, cvv, expiry)
Rails.application.config.filter_parameters += %i[passw email secret token _key crypt salt certificate otp ssn number cvv expiry]
