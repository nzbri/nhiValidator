
#' Conduct internal validity check of an NHI.
#'
#' \code{nhi_valid} Check whether the format and final check digit of a
#' New Zealand NHI (National Health Index number) are correct.
#'
#' @param nhi A character variable of the format \code{ZYX1234} (original)
#' or \code{ZYX00AX} (revised).
#'
#' @param allow_test_cases If \code{TRUE}, NHIs that start with \code{Z}
#' (reserved for testing purposes) are treated as valid. Otherwise, regard
#' them as invalid (almost certainly the right choice in real-world
#' situations).
#'
#' @param error_if_invalid If any value is an invalid NHI, option to throw 
#' an error and list the problem indexes
#' 
#' @return \code{TRUE} if the format is correct and the final check digit
#' matches the calculated value, \code{FALSE} otherwise.
#'
#' @examples
#' nhi_valid('JBX3656') # TRUE
#'
#' nhi_valid('JBX3657') # FALSE (check digit should be 6)
#'
#' nhi_valid('ZZZ00AX', allow_test_cases = TRUE) # TRUE
#'
#' nhi_valid('ZZZ00AX') # FALSE in real-world situations
#'
#' @export

nhi_valid <- function(
    nhis, 
    nhi_type = 'original format',
    allow_test_cases = FALSE,
    error_if_invalid = FALSE) {
    
    checksum = 0
    
    sum_first_six_nhi_characters <- function(x){
      sum(
        nhi_env$lookup[x[-length(x)]]*(7:2)
      )
    }
    
    nhis = toupper(nhis)
    nhi_df <- data.frame(nhis = nhis)
    # nhi_format takes care of steps 1-3
    nhi_df$type <- nhi_format(nhi_df$nhis,allow_test_cases = allow_test_cases)
    nhi_df$characters <- strsplit(nhi_df$nhis, split = '')
    nhi_df$characters[is.na(nhi_df$characters)] <- list(rep(NA_character_,7))
    
  
    nhi_df$modulo <- c(    
      'original format' = 11,
      'revised format' = 23
    )[nhi_df$type]
    
    nhi_df$last_character <- 
      lapply(nhi_df$characters,\(x)tail(x,n=1)) |> 
      unlist()
    
    nhi_df$checksum <- nhi_env$lookup[nhi_df$last_character]

    nhi_df$sumtocheck <- 
      lapply(
        nhi_df$characters,
        sum_first_six_nhi_characters
        ) |> unlist()
    
    nhi_df$is_valid <- 
      nhi_df$checksum == 
      (nhi_df$modulo - (nhi_df$sumtocheck %% nhi_df$modulo))
    
    if(error_if_invalid){
      if(any(!nhi_df$is_valid)){
        
        invalid_indices <- which(!nhi_df$is_valid)
        truncated <- ifelse(
          length(invalid_indices)>10,
          paste(paste(invalid_indices[1:10],collapse = ', '),'...'),
          paste(invalid_indices,collapse = ", ")
        )
        
        stop(paste0(
          'Invalid NHI(s) in ',length(invalid_indices),' row(s): ',
          truncated
          )
        )
      }
    }

       return(nhi_df$is_valid)
}


